-- Server Main: Spieler-Lifecycle

AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)

    local identifiers = GetPlayerIdentifiers(src)
    local license = nil
    for _, id in ipairs(identifiers) do
        if id:match('^license:') then license = id break end
    end

    if not license then
        deferrals.done('Kein gueltiges Lizenz-Identifier gefunden.')
        return
    end

    -- Ban-Pruefung
    local ban = MySQL.single.await('SELECT * FROM bans WHERE identifier = ? AND (expires_at IS NULL OR expires_at > NOW())', { license })
    if ban then
        deferrals.done(('Du bist gesperrt. Grund: %s'):format(ban.reason or 'Kein Grund angegeben'))
        return
    end

    deferrals.done()
end)

AddEventHandler('playerJoining', function()
    local src = source
    local identifiers = GetPlayerIdentifiers(src)
    local license = nil
    for _, id in ipairs(identifiers) do
        if id:match('^license:') then license = id break end
    end
    if not license then return end

    local userData = MySQL.single.await('SELECT * FROM users WHERE identifier = ?', { license })

    if not userData then
        MySQL.insert.await('INSERT INTO users (identifier, accounts, job, job_grade) VALUES (?, ?, ?, ?)', {
            license,
            json.encode({ money = Config.StartingMoney, bank = Config.StartingBank }),
            Config.DefaultJob,
            Config.DefaultJobGrade
        })
        userData = MySQL.single.await('SELECT * FROM users WHERE identifier = ?', { license })
    end

    userData.accounts = userData.accounts and json.decode(userData.accounts) or { money = Config.StartingMoney, bank = Config.StartingBank }
    userData.inventory = userData.inventory and json.decode(userData.inventory) or {}
    userData.position = userData.position and json.decode(userData.position) or nil

    Core.CreatePlayerObject(src, license, userData)
end)

AddEventHandler('playerDropped', function()
    local src = source
    local xPlayer = Core.Players[src]
    if xPlayer then
        xPlayer.save()
        Core.Players[src] = nil
    end
end)

RegisterNetEvent('core:server:onPlayerReady', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local spawnCoords = xPlayer.position or Config.DefaultSpawn
    TriggerClientEvent('core:client:spawnPlayer', src, spawnCoords, xPlayer.job, xPlayer.accounts)
end)

-- Autosave alle 5 Minuten
CreateThread(function()
    while true do
        Wait(5 * 60 * 1000)
        for _, xPlayer in pairs(Core.Players) do
            xPlayer.save()
        end
        if Config.Debug then print('^2[core_framework]^7 Autosave abgeschlossen.') end
    end
end)
