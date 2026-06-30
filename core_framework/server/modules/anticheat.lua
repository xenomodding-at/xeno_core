-- Server-seitiges Anti-Cheat-Modul
-- Nimmt periodische Reports vom Client entgegen und validiert sie serverseitig.
-- WICHTIG: Der Server vertraut dem Client nie blind - jede Meldung wird
-- gegen plausible Grenzwerte aus Config.AntiCheat geprueft, bevor reagiert wird.

Core.AntiCheat = Core.AntiCheat or {}
local violations = {} -- [source] = { count = n, lastViolation = ms }
local lastPosition = {} -- [source] = { coords = vector3, time = ms }

local function logViolation(src, vtype, details)
    local xPlayer = ESX.GetPlayerFromId(src)
    local identifier = xPlayer and xPlayer.identifier or 'unbekannt'
    local name = GetPlayerName(src) or 'unbekannt'

    if Config.Debug then
        print(('^1[AntiCheat]^7 %s (%s) - %s: %s'):format(name, identifier, vtype, details))
    end

    MySQL.insert('INSERT INTO anticheat_logs (identifier, player_name, violation_type, details, action_taken) VALUES (?, ?, ?, ?, ?)', {
        identifier, name, vtype, details, Config.AntiCheat.Action
    })

    violations[src] = violations[src] or { count = 0, lastViolation = 0 }
    local v = violations[src]
    local now = GetGameTimer()

    if now - v.lastViolation > Config.AntiCheat.ViolationDecayTime then
        v.count = 0
    end

    v.count = v.count + 1
    v.lastViolation = now

    if v.count >= Config.AntiCheat.MaxViolationsBeforeAction then
        Core.AntiCheat.Punish(src, vtype, details)
        v.count = 0
    end
end

function Core.AntiCheat.Punish(src, vtype, details)
    local xPlayer = ESX.GetPlayerFromId(src)
    local identifier = xPlayer and xPlayer.identifier or 'unbekannt'

    if Config.AntiCheat.Action == 'kick' then
        DropPlayer(src, Config.AntiCheat.KickMessage)
    elseif Config.AntiCheat.Action == 'ban' then
        MySQL.insert('INSERT INTO bans (identifier, reason, banned_by) VALUES (?, ?, ?)', {
            identifier, ('Auto-Ban: %s (%s)'):format(vtype, details), 'AntiCheat'
        })
        DropPlayer(src, Config.AntiCheat.KickMessage)
    end
    -- 'log' loest keine Aktion aus, nur Protokollierung
end

-- ===== POSITIONS-/GESCHWINDIGKEITSPRUEFUNG =====
RegisterNetEvent('core:anticheat:reportPosition', function(coords, vehicleClass, isInVehicle)
    local src = source
    if not Config.AntiCheat.Enabled then return end

    local now = GetGameTimer()
    local last = lastPosition[src]
    lastPosition[src] = { coords = coords, time = now }

    if not last then return end

    local dt = (now - last.time) / 1000.0
    if dt <= 0 then return end

    local dist = GetVectorDistance(coords, last.coords)
    local speed = dist / dt

    local maxSpeed = Config.AntiCheat.MaxSpeed.onFoot
    if isInVehicle then
        maxSpeed = Config.AntiCheat.MaxSpeed[vehicleClass] or Config.AntiCheat.MaxSpeed.car
    end

    -- Teleport-Erkennung: riesige Distanz in kurzer Zeit ohne plausible Geschwindigkeit
    if dist > Config.AntiCheat.TeleportDistanceThreshold and speed > maxSpeed * 3 then
        logViolation(src, 'teleport', ('Distanz: %.1fm in %.2fs'):format(dist, dt))
        return
    end

    if speed > maxSpeed then
        logViolation(src, 'speedhack', ('Geschwindigkeit: %.1f m/s (Limit: %.1f)'):format(speed, maxSpeed))
    end
end)

-- ===== GOD-MODE / GESUNDHEITSPRUEFUNG =====
RegisterNetEvent('core:anticheat:reportHealth', function(health, armor, wasDamaged, expectedDamage)
    local src = source
    if not Config.AntiCheat.Enabled or not Config.AntiCheat.GodmodeCheck then return end

    -- Wenn Client meldet, dass Schaden zugefuegt wurde, aber Health sich nicht
    -- entsprechend veraendert hat, ist das verdaechtig auf Godmode/Damage-Block.
    if wasDamaged and expectedDamage and expectedDamage > 0 then
        logViolation(src, 'godmode_suspect', ('Erwarteter Schaden %.1f wurde nicht uebernommen'):format(expectedDamage))
    end
end)

-- ===== WAFFEN-SCHADEN PRUEFUNG =====
local baseWeaponDamage = {
    ['WEAPON_PISTOL'] = 25,
    ['WEAPON_COMBATPISTOL'] = 28,
    ['WEAPON_SMG'] = 24,
    ['WEAPON_ASSAULTRIFLE'] = 30,
    ['WEAPON_CARBINERIFLE'] = 32,
    ['WEAPON_SNIPERRIFLE'] = 100,
    ['WEAPON_PUMPSHOTGUN'] = 80
}

RegisterNetEvent('core:anticheat:reportDamageDealt', function(weaponHash, weaponName, damageAmount, targetSrc)
    local src = source
    if not Config.AntiCheat.Enabled or not Config.AntiCheat.WeaponDamageCheck then return end

    local base = baseWeaponDamage[weaponName]
    if not base then return end -- unbekannte Waffe -> keine Bewertung moeglich

    local maxAllowed = base * Config.AntiCheat.MaxWeaponDamageMultiplier
    if damageAmount > maxAllowed then
        logViolation(src, 'weapon_damage_modified', ('Waffe %s: %.1f Schaden (Limit %.1f)'):format(weaponName, damageAmount, maxAllowed))
    end
end)

-- ===== NOCLIP-ERKENNUNG =====
RegisterNetEvent('core:anticheat:reportNoclipSuspicion', function(coords, isCollisionDisabled)
    local src = source
    if not Config.AntiCheat.Enabled or not Config.AntiCheat.NoclipCheck then return end

    if isCollisionDisabled then
        logViolation(src, 'noclip', ('Kollision deaktiviert bei %.1f, %.1f, %.1f'):format(coords.x, coords.y, coords.z))
    end
end)

-- ===== WAFFEN-GIVE-CHEAT PRUEFUNG =====
-- Wird ausgeloest, wenn ein Client eine Waffe meldet, die ihm nie serverseitig
-- ueber ein erlaubtes Event (Shop, Job, Admin) gegeben wurde.
Core.AntiCheat.GrantedWeapons = Core.AntiCheat.GrantedWeapons or {} -- [src] = { [weaponName] = true }

function Core.AntiCheat.GrantWeapon(src, weaponName)
    Core.AntiCheat.GrantedWeapons[src] = Core.AntiCheat.GrantedWeapons[src] or {}
    Core.AntiCheat.GrantedWeapons[src][weaponName] = true
end
exports('AntiCheatGrantWeapon', Core.AntiCheat.GrantWeapon)

RegisterNetEvent('core:anticheat:reportWeaponPossession', function(weaponName)
    local src = source
    if not Config.AntiCheat.Enabled or not Config.AntiCheat.GiveWeaponCheck then return end

    local granted = Core.AntiCheat.GrantedWeapons[src]
    if not granted or not granted[weaponName] then
        logViolation(src, 'ungranted_weapon', ('Waffe ohne Berechtigung: %s'):format(weaponName))
    end
end)

-- ===== GELD-EXPLOIT PRUEFUNG =====
-- Vergleicht serverseitig bekannte Kontostaende mit Client-Anzeige-Reports,
-- um manipulierte HUD-/Money-Trigger zu erkennen, die echte Events faelschen.
RegisterNetEvent('core:anticheat:reportClientMoneyDisplay', function(displayedAmount)
    local src = source
    if not Config.AntiCheat.Enabled or not Config.AntiCheat.MoneyCheck then return end

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if displayedAmount ~= xPlayer.getMoney() then
        logViolation(src, 'money_display_mismatch', ('Client zeigt %d, Server hat %d'):format(displayedAmount, xPlayer.getMoney()))
    end
end)

-- Aufräumen bei Disconnect
AddEventHandler('playerDropped', function()
    local src = source
    violations[src] = nil
    lastPosition[src] = nil
    if Core.AntiCheat.GrantedWeapons then Core.AntiCheat.GrantedWeapons[src] = nil end
end)
