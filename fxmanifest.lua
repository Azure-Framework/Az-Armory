fx_version 'cerulean'
game 'gta5'

author 'yours truly'
description 'Minimal Armory UI (client/server) — provides armory NUI + spawn logic'
version '1.0.0'


lua54 'yes'


shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}


client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}


exports {
    'openArmoryNui'
}


ui_page 'html/index.html'


files {
    'html/index.html',
    'html/images/*'
}






