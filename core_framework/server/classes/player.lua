-- ESX-kompatible Player-Klasse
-- Stellt dieselben Methoden bereit wie xPlayer aus es_extended,
-- damit bestehende ESX-Scripts ohne Anpassung funktionieren.

Core = Core or {}
Core.Players = {} -- [source] = playerObject

local function CreatePlayerObject(source, identifier, userData)
    local self = {}

    self.source = source
    self.identifier = identifier
    self.accounts = userData.accounts or { money = Config.StartingMoney, bank = Config.StartingBank }
    self.job = { name = userData.job or Config.DefaultJob, grade = userData.job_grade or Config.DefaultJobGrade }
    self.inventory = userData.inventory or {}
    self.firstname = userData.firstname
    self.lastname = userData.lastname
    self.position = userData.position

    -- ===== GELD =====
    function self.getMoney()
        return self.accounts.money or 0
    end

    function self.setMoney(amount)
        self.accounts.money = math.max(0, RoundNumber(amount))
        TriggerClientEvent('core:client:moneyUpdate', self.source, 'money', self.accounts.money)
    end

    function self.addMoney(amount)
        self.setMoney(self.getMoney() + amount)
    end

    function self.removeMoney(amount)
        if self.getMoney() < amount then return false end
        self.setMoney(self.getMoney() - amount)
        return true
    end

    function self.getAccount(name)
        return { name = name, money = self.accounts[name] or 0 }
    end

    function self.setAccountMoney(name, amount)
        self.accounts[name] = math.max(0, RoundNumber(amount))
        TriggerClientEvent('core:client:moneyUpdate', self.source, name, self.accounts[name])
    end

    function self.addAccountMoney(name, amount)
        self.setAccountMoney(name, (self.accounts[name] or 0) + amount)
    end

    function self.removeAccountMoney(name, amount)
        if (self.accounts[name] or 0) < amount then return false end
        self.setAccountMoney(name, self.accounts[name] - amount)
        return true
    end

    -- ===== JOB =====
    function self.getJob()
        return self.job
    end

    function self.setJob(jobName, grade)
        if not Config.Jobs[jobName] then return false end
        if not Config.Jobs[jobName].grades[grade] then grade = 0 end

        self.job.name = jobName
        self.job.grade = grade
        self.job.label = Config.Jobs[jobName].label
        self.job.grade_label = Config.Jobs[jobName].grades[grade].label
        self.job.salary = Config.Jobs[jobName].grades[grade].salary

        TriggerClientEvent('core:client:jobUpdate', self.source, self.job)
        TriggerClientEvent('esx:setJob', self.source, self.job) -- ESX-Kompatibilitaet
        return true
    end

    -- ===== INVENTAR (Stub - Basis-Implementierung) =====
    function self.getInventoryItem(item)
        for _, v in pairs(self.inventory) do
            if v.name == item then return v end
        end
        return nil
    end

    function self.addInventoryItem(item, count)
        count = count or 1
        local existing = self.getInventoryItem(item)
        if existing then
            existing.count = existing.count + count
        else
            table.insert(self.inventory, { name = item, count = count })
        end
        TriggerClientEvent('core:client:inventoryUpdate', self.source, self.inventory)
        TriggerClientEvent('esx:addInventoryItem', self.source, item, count)
    end

    function self.removeInventoryItem(item, count)
        count = count or 1
        local existing = self.getInventoryItem(item)
        if not existing or existing.count < count then return false end
        existing.count = existing.count - count
        if existing.count <= 0 then
            for i, v in ipairs(self.inventory) do
                if v.name == item then table.remove(self.inventory, i) break end
            end
        end
        TriggerClientEvent('core:client:inventoryUpdate', self.source, self.inventory)
        TriggerClientEvent('esx:removeInventoryItem', self.source, item, count)
        return true
    end

    -- ===== IDENTITAET =====
    function self.setIdentity(firstname, lastname, dob, sex, height)
        self.firstname, self.lastname = firstname, lastname
        self.dateofbirth, self.sex, self.height = dob, sex, height
    end

    -- ===== PERSISTENZ =====
    function self.save()
        MySQL.update.await([[
            UPDATE users SET accounts = ?, job = ?, job_grade = ?, inventory = ?, position = ?, last_seen = NOW()
            WHERE identifier = ?
        ]], {
            json.encode(self.accounts),
            self.job.name,
            self.job.grade,
            json.encode(self.inventory),
            json.encode(self.position or {}),
            self.identifier
        })
    end

    return self
end

function Core.CreatePlayerObject(source, identifier, userData)
    local obj = CreatePlayerObject(source, identifier, userData)
    Core.Players[source] = obj
    return obj
end

-- ESX-kompatible globale Lookups
ESX = ESX or {}

function ESX.GetPlayerFromId(source)
    return Core.Players[source]
end

function ESX.GetPlayerFromIdentifier(identifier)
    for _, p in pairs(Core.Players) do
        if p.identifier == identifier then return p end
    end
    return nil
end

function GetPlayerFromId(source)
    return Core.Players[source]
end

function GetPlayerFromIdentifier(identifier)
    return ESX.GetPlayerFromIdentifier(identifier)
end
