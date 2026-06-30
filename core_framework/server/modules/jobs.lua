-- Jobs-Modul

RegisterNetEvent('core:server:setJob', function(targetSrc, jobName, grade)
    local src = source
    -- Berechtigungspruefung sollte ueber ACE-Permissions des Admin-Systems erfolgen
    if not IsPlayerAceAllowed(src, 'core.admin') then return end

    local xTarget = ESX.GetPlayerFromId(targetSrc)
    if not xTarget then return end

    if xTarget.setJob(jobName, grade or 0) then
        TriggerClientEvent('esx:showNotification', targetSrc, _L('job_set', Config.Jobs[jobName].label))
    end
end)

function Core.GetJobs()
    return Config.Jobs
end

exports('GetJobs', Core.GetJobs)
