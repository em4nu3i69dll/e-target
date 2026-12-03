fx_version 'cerulean'
game 'gta5'

author 'Emanuel Nazareno Duarte (EM4NU3L69dll)'
description 'Sistema de interacciones visuales para QBCore'
version '1.0.0'
license 'MIT'
repository 'https://github.com/EM4NU3L69dll/e-target'

lua54 'yes'

dependency 'qb-core'

shared_script 'configuracion.lua'

client_script 'cliente/principal.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/estilos.css',
    'html/interfaz.js'
}
