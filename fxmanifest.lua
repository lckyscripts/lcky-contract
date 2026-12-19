fx_version 'cerulean'
game 'gta5'

description 'Advanced Job Contract System'
version '1.0.0'
author 'LuckyScripts'

lua54 'yes'

ui_page 'web/dist/index.html'

files {
    'locales/*.json',
    'web/dist/**/*'
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/bridge/framework/*.lua',
    'shared/bridge/target/*.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'oxmysql'
}

escrow_ignore {
    'client/*.lua',
    'shared/*.lua',
    'shared/**/*.lua',
    'shared/**/**/*.lua',
    'server/*.lua',
    'web/**'
}
