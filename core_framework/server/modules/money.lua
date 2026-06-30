-- Money-Modul: Events fuer Geldtransaktionen, server-autoritativ

RegisterNetEvent('core:server:requestPayCheck', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local jobCfg = Config.Jobs[xPlayer.job.name]
    if not jobCfg then return end
    local grade = jobCfg.grades[xPlayer.job.grade]
    if not grade then return end

    xPlayer.addAccountMoney('bank', grade.salary)
end)

-- Geschuetzte Transfer-Funktion, die andere Module/Resources nutzen koennen
function Core.TransferMoney(sourceA, sourceB, amount)
    local pA, pB = ESX.GetPlayerFromId(sourceA), ESX.GetPlayerFromId(sourceB)
    if not pA or not pB or amount <= 0 then return false end
    if not pA.removeMoney(amount) then return false end
    pB.addMoney(amount)
    return true
end

exports('TransferMoney', Core.TransferMoney)
