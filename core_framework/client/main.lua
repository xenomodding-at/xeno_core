-- Client Main

local playerLoaded = false

AddEventHandler('playerSpawned', function()
    if playerLoaded then return end
    TriggerServerEvent('core:server:onPlayerReady')
end)

RegisterNetEvent('core:client:spawnPlayer', function(coords, job, accounts)
    local ped = PlayerPedId()
    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, true)
    playerLoaded = true

    PlayerData = PlayerData or {}
    PlayerData.job = job
    PlayerData.accounts = accounts

    TriggerEvent('esx:playerLoaded', PlayerData) -- ESX-Kompatibilitaet
end)

RegisterNetEvent('core:client:moneyUpdate', function(account, amount)
    PlayerData = PlayerData or {}
    PlayerData.accounts = PlayerData.accounts or {}
    PlayerData.accounts[account] = amount
end)

RegisterNetEvent('core:client:jobUpdate', function(job)
    PlayerData = PlayerData or {}
    PlayerData.job = job
end)

RegisterNetEvent('core:client:inventoryUpdate', function(inventory)
    PlayerData = PlayerData or {}
    PlayerData.inventory = inventory
end)

-- Periodisches Senden der Client-Money-Anzeige zur AntiCheat-Validierung
CreateThread(function()
    while true do
        Wait(Config.AntiCheat.ReportInterval)
        if PlayerData and PlayerData.accounts and PlayerData.accounts.money then
            TriggerServerEvent('core:anticheat:reportClientMoneyDisplay', PlayerData.accounts.money)
        end
    end
end)
