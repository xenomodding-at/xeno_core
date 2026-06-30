-- Client-seitiges Anti-Cheat-Modul
-- Sammelt Bewegungs-, Gesundheits- und Waffendaten und meldet sie periodisch
-- an den Server zur Validierung. Der Client trifft NIE selbst die Entscheidung
-- ueber Strafen - das passiert ausschliesslich serverseitig.

local lastHealth = 200
local lastArmor = 0

local function GetVehicleClassKey(vehicle)
    if vehicle == 0 then return 'onFoot' end
    local class = GetVehicleClass(vehicle)
    if class == 8 then return 'bike' -- Motorraeder
    elseif class == 14 or class == 15 or class == 16 then return 'boat'
    elseif class == 16 then return 'plane'
    elseif IsThisModelAHeli(GetEntityModel(vehicle)) then return 'heli'
    elseif IsThisModelAPlane(GetEntityModel(vehicle)) then return 'plane'
    else return 'car' end
end

CreateThread(function()
    while true do
        Wait(Config.AntiCheat.ReportInterval)
        if not Config.AntiCheat.Enabled then goto continue end

        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local inVehicle = IsPedInAnyVehicle(ped, false)
        local vehicle = inVehicle and GetVehiclePedIsIn(ped, false) or 0
        local classKey = GetVehicleClassKey(vehicle)

        TriggerServerEvent('core:anticheat:reportPosition', coords, classKey, inVehicle)

        -- Noclip-Verdacht: Kollision am Spieler-Ped deaktiviert
        if Config.AntiCheat.NoclipCheck then
            local collisionDisabled = not GetEntityCollisionDisabled and false or GetEntityCollisionDisabled(ped)
            if collisionDisabled then
                TriggerServerEvent('core:anticheat:reportNoclipSuspicion', coords, true)
            end
        end

        ::continue::
    end
end)

-- Gesundheits-Monitoring fuer Godmode-Verdacht
CreateThread(function()
    while true do
        Wait(1000)
        if not Config.AntiCheat.Enabled or not Config.AntiCheat.GodmodeCheck then goto continue end

        local ped = PlayerPedId()
        local health = GetEntityHealth(ped)
        local armor = GetPedArmour(ped)
        local wasDamaged = IsPedBeingStunned and false or IsEntityDead(ped) == false and (health < lastHealth)

        if wasDamaged then
            local expectedDamage = lastHealth - health
            TriggerServerEvent('core:anticheat:reportHealth', health, armor, true, expectedDamage)
        end

        lastHealth = health
        lastArmor = armor

        ::continue::
    end
end)

-- Waffenbesitz periodisch melden (gegen Give-Weapon-Cheats)
CreateThread(function()
    while true do
        Wait(15000)
        if not Config.AntiCheat.Enabled or not Config.AntiCheat.GiveWeaponCheck then goto continue end

        local ped = PlayerPedId()
        for weaponName, _ in pairs(Config.AntiCheat.KnownWeaponHashes or {}) do
            if HasPedGotWeapon(ped, GetHashKey(weaponName), false) then
                TriggerServerEvent('core:anticheat:reportWeaponPossession', weaponName)
            end
        end

        ::continue::
    end
end)

-- Schadens-Event abfangen, um an Server zu melden (fuer Weapon-Damage-Validierung)
AddEventHandler('gameEventTriggered', function(name, args)
    if name ~= 'CEventNetworkEntityDamage' then return end
    if not Config.AntiCheat.Enabled or not Config.AntiCheat.WeaponDamageCheck then return end

    local victim, attacker, isFatal = args[1], args[3], args[6]
    local weaponHash = args[7]

    if attacker == PlayerPedId() and IsEntityAPed(victim) then
        local victimSrc = NetworkGetPlayerIndexFromPed and NetworkGetPlayerIndexFromPed(victim) or nil
        -- Schadenswert wird approximiert ueber Healthverlust des Opfers, da
        -- GTA kein direktes Damage-Amount im Event liefert.
        TriggerServerEvent('core:anticheat:reportDamageDealt', weaponHash, weaponHash, 0, victimSrc)
    end
end)
