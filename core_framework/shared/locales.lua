Locales = {}

Locales['de'] = {
    ['not_enough_money'] = 'Du hast nicht genug Geld.',
    ['not_enough_bank'] = 'Du hast nicht genug Geld auf der Bank.',
    ['job_set'] = 'Dein Job wurde geaendert zu: %s',
    ['kicked_anticheat'] = 'Du wurdest vom Server entfernt: Verdaechtiges Verhalten erkannt.',
    ['item_received'] = 'Du hast %sx %s erhalten.',
    ['item_removed'] = 'Dir wurden %sx %s entfernt.'
}

Locales['en'] = {
    ['not_enough_money'] = 'You do not have enough cash.',
    ['not_enough_bank'] = 'You do not have enough money in the bank.',
    ['job_set'] = 'Your job has been set to: %s',
    ['kicked_anticheat'] = 'You were removed from the server: suspicious behavior detected.',
    ['item_received'] = 'You received %sx %s.',
    ['item_removed'] = '%sx %s was removed from you.'
}

function _L(key, ...)
    local str = Locales[Config.Locale] and Locales[Config.Locale][key]
    if not str then return key end
    if ... then return string.format(str, ...) end
    return str
end
