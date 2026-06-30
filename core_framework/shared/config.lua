Config = {}

Config.Locale = 'de'

Config.DefaultSpawn = vector3(-269.4, -955.3, 31.2)
Config.StartingMoney = 5000
Config.StartingBank = 0
Config.DefaultJob = 'unemployed'
Config.DefaultJobGrade = 0

Config.MultiChar = false -- mehrere Charaktere pro Lizenz erlauben

Config.Jobs = {
    unemployed = {
        label = 'Arbeitslos',
        grades = {
            [0] = { label = 'Arbeitslos', salary = 200 }
        }
    },
    police = {
        label = 'Polizei',
        grades = {
            [0] = { label = 'Rekrut', salary = 600 },
            [1] = { label = 'Officer', salary = 750 },
            [2] = { label = 'Sergeant', salary = 900 },
            [3] = { label = 'Chief', salary = 1200 }
        }
    },
    ambulance = {
        label = 'Rettungsdienst',
        grades = {
            [0] = { label = 'Praktikant', salary = 550 },
            [1] = { label = 'Sanitaeter', salary = 700 },
            [2] = { label = 'Arzt', salary = 950 }
        }
    }
}

-- ============================
-- ANTI-CHEAT KONFIGURATION
-- ============================
Config.AntiCheat = {
    Enabled = true,

    -- wie oft (ms) der Client seine Werte an den Server meldet
    ReportInterval = 2000,

    -- Toleranzwerte
    MaxSpeed = {
        car = 130.0,        -- m/s realistisches Maximum inkl. Boost-Puffer
        bike = 40.0,
        boat = 60.0,
        plane = 250.0,
        heli = 120.0,
        onFoot = 12.0
    },

    TeleportDistanceThreshold = 100.0, -- Meter pro Report-Intervall, die ohne Fahrzeug/Fallschirm verdaechtig sind
    TeleportGraceEvents = { 'esx:spawnPlayer', 'core:teleport' }, -- Events, die einen Teleport legitimieren

    NoclipCheck = true,
    GodmodeCheck = true,
    WeaponDamageCheck = true,
    MaxWeaponDamageMultiplier = 1.5, -- erlaubte Abweichung vom Basiswert

    GiveWeaponCheck = true,
    MoneyCheck = true, -- prueft client-seitig gemeldete Geldaenderungen gegen Server-Log
    InventoryCheck = true,

    -- Aktionen bei erkanntem Cheat
    Action = 'kick', -- 'kick' | 'ban' | 'log'
    KickMessage = 'Cheat-Erkennung: Verdaechtiges Verhalten festgestellt.',
    ScreenshotOnDetect = false, -- benoetigt screenshot-basic Resource falls aktiviert

    -- Verstoesse bis Sanktion (Schutz vor False-Positives durch Lag-Spikes)
    MaxViolationsBeforeAction = 3,
    ViolationDecayTime = 60000 -- ms bis ein Verstoss wieder "vergessen" wird
}

Config.Debug = true
