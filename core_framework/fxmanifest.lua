fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'core_framework'
author 'Custom'
version '0.1.0'
description 'ESX-kompatibler Core-Ersatz fuer es_extended mit integriertem Anti-Cheat'

shared_scripts {
    '@oxmysql/lib/MySQL.lua',
    'shared/config.lua',
    'shared/locales.lua',
    'shared/functions.lua'
}

server_scripts {
    'server/database/init.lua',
    'server/classes/player.lua',
    'server/modules/money.lua',
    'server/modules/jobs.lua',
    'server/modules/inventory.lua',
    'server/modules/anticheat.lua',
    'server/main.lua'
}

client_scripts {
    'client/modules/anticheat.lua',
    'client/main.lua'
}

dependencies {
    'oxmysql'
}

server_exports {
    'GetPlayerFromId',
    'GetPlayerFromIdentifier',
    'CreatePlayer'
}
