-- Inventory-Modul (Basis-Stub, fuer ox_inventory o.ae. spaeter austauschbar)

Core.Items = Core.Items or {} -- registrierte nutzbare Items: [name] = callback

function Core.RegisterUsableItem(itemName, cb)
    Core.Items[itemName] = cb
end

-- ESX-Kompatibilitaet
function ESX.RegisterUsableItem(itemName, cb)
    Core.RegisterUsableItem(itemName, cb)
end

RegisterNetEvent('core:server:useItem', function(itemName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local item = xPlayer.getInventoryItem(itemName)
    if not item or item.count < 1 then return end

    local cb = Core.Items[itemName]
    if cb then cb(src, item) end
end)

RegisterNetEvent('core:server:giveItem', function(targetSrc, itemName, count)
    local src = source
    if not IsPlayerAceAllowed(src, 'core.admin') then return end

    local xTarget = ESX.GetPlayerFromId(targetSrc)
    if not xTarget then return end

    xTarget.addInventoryItem(itemName, count or 1)
end)
