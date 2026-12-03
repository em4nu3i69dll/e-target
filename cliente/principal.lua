local Nucleo = exports['qb-core']:GetCoreObject()

local interfazVisible = false
local puntoActivo = nil
local opcionesActivas = {}
local indiceActivo = 1
local ultimaRueda = 0
local ultimaInteraccion = 0
local interaccionBloqueadaHasta = 0
local puntosDinamicos = {}
local puntosConfigurados = {}

local function tiempoActual()
    return GetGameTimer()
end

local function sePresiono(control)
    return IsControlJustPressed(0, control) or IsDisabledControlJustPressed(0, control)
end

local function obtenerGrado(grupo)
    local grado = grupo and grupo.grade or 0
    if type(grado) == 'table' then
        return tonumber(grado.level or grado.nivel or grado[1] or 0) or 0
    end
    return tonumber(grado) or 0
end

local function cumpleGrupo(restriccion, grupo)
    if restriccion == nil then return true end
    if type(restriccion) == 'string' then
        return grupo and grupo.name == restriccion
    end
    if type(restriccion) ~= 'table' or not grupo or not grupo.name then return false end

    if restriccion.nombre then
        local minimo = tonumber(restriccion.grado or 0) or 0
        return grupo.name == restriccion.nombre and obtenerGrado(grupo) >= minimo
    end

    for _, nombre in ipairs(restriccion) do
        if grupo.name == nombre then return true end
    end

    local minimo = restriccion[grupo.name]
    if minimo ~= nil then
        return obtenerGrado(grupo) >= (tonumber(minimo) or 0)
    end

    return false
end

local function tieneObjetos(restriccion)
    if restriccion == nil then return true end
    local objetos = type(restriccion) == 'table' and restriccion or { restriccion }
    for _, objeto in ipairs(objetos) do
        local correcto, tiene = pcall(function()
            return Nucleo.Functions.HasItem(objeto)
        end)
        if not correcto or not tiene then return false end
    end
    return true
end

local function normalizarOpciones(opciones)
    if type(opciones) ~= 'table' then return {} end

    local resultado = {}
    for _, opcion in ipairs(opciones) do
        if type(opcion) == 'table' and type(opcion.accion) == 'string' and opcion.accion ~= '' then
            local tipoAccion = opcion.tipoAccion or 'evento_cliente'
            if tipoAccion == 'evento_cliente' or tipoAccion == 'evento_servidor' or tipoAccion == 'comando' then
                resultado[#resultado + 1] = opcion
            end
        end
    end

    return resultado
end

local function normalizarPunto(datos)
    if type(datos) ~= 'table' then return nil end

    local identificador = tostring(datos.identificador or '')
    local coordenadas = datos.coordenadas
    if identificador == '' or not coordenadas then return nil end

    local x = coordenadas.x or coordenadas[1]
    local y = coordenadas.y or coordenadas[2]
    local z = coordenadas.z or coordenadas[3]
    if not x or not y or not z then return nil end

    local opciones = normalizarOpciones(datos.opciones)
    if #opciones == 0 then return nil end

    local distancia = tonumber(datos.distancia) or Configuracion.DistanciaPredeterminada
    if distancia <= 0 then distancia = Configuracion.DistanciaPredeterminada end

    return {
        identificador = identificador,
        titulo = datos.titulo or 'Interacción',
        subtitulo = datos.subtitulo or '',
        coordenadas = vector3(x + 0.0, y + 0.0, z + 0.0),
        distancia = distancia,
        alturaOrigen = tonumber(datos.alturaOrigen) or Configuracion.AlturaOrigenPredeterminada,
        opciones = opciones
    }
end

local function obtenerPuntos()
    local puntos = {}
    for identificador, punto in pairs(puntosConfigurados) do
        puntos[identificador] = punto
    end
    for identificador, punto in pairs(puntosDinamicos) do
        puntos[identificador] = punto
    end
    return puntos
end

local function opcionDisponible(opcion, datosJugador)
    if not cumpleGrupo(opcion.trabajos, datosJugador.job) then return false end
    if not cumpleGrupo(opcion.bandas, datosJugador.gang) then return false end
    if not tieneObjetos(opcion.objetos) then return false end
    return true
end

local function obtenerOpcionesDisponibles(punto, datosJugador)
    local opciones = {}
    for _, opcion in ipairs(punto.opciones) do
        if opcionDisponible(opcion, datosJugador) then
            opciones[#opciones + 1] = opcion
        end
    end
    return opciones
end

local function obtenerPuntoCercano()
    local jugador = PlayerPedId()
    local coordenadasJugador = GetEntityCoords(jugador)
    local datosJugador = Nucleo.Functions.GetPlayerData() or {}
    local puntoCercano = nil
    local opcionesCercanas = nil
    local distanciaCercana = math.huge

    for _, punto in pairs(obtenerPuntos()) do
        local distancia = #(coordenadasJugador - punto.coordenadas)
        if distancia <= punto.distancia and distancia < distanciaCercana then
            local opciones = obtenerOpcionesDisponibles(punto, datosJugador)
            if #opciones > 0 then
                puntoCercano = punto
                opcionesCercanas = opciones
                distanciaCercana = distancia
            end
        end
    end

    return puntoCercano, opcionesCercanas
end

local function ocultarInterfaz()
    if interfazVisible then
        SendNUIMessage({
            accion = 'interaccion:actualizar',
            visible = false
        })
    end
    interfazVisible = false
end

local function mostrarInterfaz(punto, opciones, indice)
    local visibleEnPantalla, origenX, origenY = GetScreenCoordFromWorldCoord(
        punto.coordenadas.x,
        punto.coordenadas.y,
        punto.coordenadas.z + punto.alturaOrigen
    )
    local anclaX = 0.5
    local anclaY = 0.5
    local posicionOrigenX = 0.5
    local posicionOrigenY = 0.5

    if visibleEnPantalla then
        posicionOrigenX = origenX
        posicionOrigenY = origenY
        anclaX = math.min(0.78, math.max(0.22, origenX + 0.14))
        anclaY = math.min(0.84, math.max(0.16, origenY))
    end

    local opcionesInterfaz = {}
    for numero, opcion in ipairs(opciones) do
        opcionesInterfaz[numero] = {
            etiqueta = opcion.etiqueta or ('Opción ' .. numero),
            icono = opcion.icono or 'fa-solid fa-circle'
        }
    end

    SendNUIMessage({
        accion = 'interaccion:actualizar',
        visible = true,
        titulo = punto.titulo,
        subtitulo = punto.subtitulo,
        opciones = opcionesInterfaz,
        seleccionado = indice,
        anclaX = anclaX,
        anclaY = anclaY,
        origenX = posicionOrigenX,
        origenY = posicionOrigenY,
        tieneAncla = visibleEnPantalla
    })
    interfazVisible = true
end

local function ejecutarOpcion(opcion)
    local tipoAccion = opcion.tipoAccion or 'evento_cliente'
    if tipoAccion == 'evento_cliente' then
        TriggerEvent(opcion.accion, opcion.argumentos)
    elseif tipoAccion == 'evento_servidor' then
        TriggerServerEvent(opcion.accion, opcion.argumentos)
    elseif tipoAccion == 'comando' then
        ExecuteCommand(opcion.accion)
    end
end

local function activarOpcion()
    if not puntoActivo or not opcionesActivas[indiceActivo] then return false end
    if tiempoActual() - ultimaInteraccion <= Configuracion.EnfriamientoInteraccion then return false end

    ultimaInteraccion = tiempoActual()
    interaccionBloqueadaHasta = tiempoActual() + 450
    local opcion = opcionesActivas[indiceActivo]
    ocultarInterfaz()
    ejecutarOpcion(opcion)
    return true
end

local function agregarPunto(datos)
    local punto = normalizarPunto(datos)
    if not punto then return false end
    puntosDinamicos[punto.identificador] = punto
    return true
end

local function eliminarPunto(identificador)
    local clave = tostring(identificador or '')
    if clave == '' or not puntosDinamicos[clave] then return false end

    puntosDinamicos[clave] = nil
    if puntoActivo and puntoActivo.identificador == clave then
        puntoActivo = nil
        opcionesActivas = {}
        indiceActivo = 1
        ocultarInterfaz()
    end
    return true
end

local function actualizarOpciones(identificador, opciones)
    local clave = tostring(identificador or '')
    local punto = puntosDinamicos[clave]
    local opcionesNormalizadas = normalizarOpciones(opciones)
    if not punto or #opcionesNormalizadas == 0 then return false end

    punto.opciones = opcionesNormalizadas
    return true
end

local function limpiarPuntos()
    puntosDinamicos = {}
    puntoActivo = nil
    opcionesActivas = {}
    indiceActivo = 1
    ocultarInterfaz()
end

exports('agregarPunto', agregarPunto)
exports('eliminarPunto', eliminarPunto)
exports('actualizarOpciones', actualizarOpciones)
exports('limpiarPuntos', limpiarPuntos)

local identificadorPrueba = 'e_target_prueba'

RegisterNetEvent('e-target:cliente:mostrarPrueba', function(texto)
    Nucleo.Functions.Notify(tostring(texto), 'primary', 3500)
end)

RegisterCommand('testetarget', function()
    if puntosDinamicos[identificadorPrueba] then
        eliminarPunto(identificadorPrueba)
        Nucleo.Functions.Notify('Punto de prueba eliminado.', 'error', 3000)
        return
    end

    local jugador = PlayerPedId()
    local coordenadas = GetEntityCoords(jugador)
    local direccion = GetEntityForwardVector(jugador)
    local ubicacion = vector3(
        coordenadas.x + (direccion.x * 1.4),
        coordenadas.y + (direccion.y * 1.4),
        coordenadas.z - 0.95
    )

    agregarPunto({
        identificador = identificadorPrueba,
        titulo = 'E-TARGET',
        subtitulo = 'Ruedita para elegir · E para abrir',
        coordenadas = ubicacion,
        distancia = 2.2,
        opciones = {
            {
                etiqueta = 'Desarrollado por EM4NU3L69dll',
                icono = 'fa-solid fa-code',
                tipoAccion = 'evento_cliente',
                accion = 'e-target:cliente:mostrarPrueba',
                argumentos = 'Desarrollado por EM4NU3L69dll'
            },
            {
                etiqueta = 'Inspirado en FamilyRP',
                icono = 'fa-solid fa-heart',
                tipoAccion = 'evento_cliente',
                accion = 'e-target:cliente:mostrarPrueba',
                argumentos = 'Inspirado en FamilyRP'
            },
            {
                etiqueta = 'Sistema opensource de targets',
                icono = 'fa-solid fa-code-branch',
                tipoAccion = 'evento_cliente',
                accion = 'e-target:cliente:mostrarPrueba',
                argumentos = 'Sistema opensource de targets'
            }
        }
    })

    Nucleo.Functions.Notify('Punto de prueba creado.', 'success', 3000)
end, false)

CreateThread(function()
    for _, datos in ipairs(Configuracion.Puntos or {}) do
        local punto = normalizarPunto(datos)
        if punto then
            puntosConfigurados[punto.identificador] = punto
        end
    end

    while true do
        local espera = 500
        if Configuracion.Habilitado then
            local punto, opciones = obtenerPuntoCercano()
            local interfazExternaActiva = IsNuiFocused()

            if punto and not interfazExternaActiva and tiempoActual() >= interaccionBloqueadaHasta then
                espera = 0
                if not puntoActivo or puntoActivo.identificador ~= punto.identificador then
                    puntoActivo = punto
                    opcionesActivas = opciones
                    indiceActivo = 1
                else
                    opcionesActivas = opciones
                    if indiceActivo > #opcionesActivas then indiceActivo = 1 end
                end

                DisableControlAction(0, 14, true)
                DisableControlAction(0, 15, true)

                local enfriamiento = math.max(25, math.floor(Configuracion.EnfriamientoRueda * 0.45))
                if sePresiono(15) and tiempoActual() - ultimaRueda > enfriamiento then
                    ultimaRueda = tiempoActual()
                    indiceActivo = indiceActivo - 1
                    if indiceActivo < 1 then indiceActivo = #opcionesActivas end
                elseif sePresiono(14) and tiempoActual() - ultimaRueda > enfriamiento then
                    ultimaRueda = tiempoActual()
                    indiceActivo = indiceActivo + 1
                    if indiceActivo > #opcionesActivas then indiceActivo = 1 end
                end

                local activada = false
                if sePresiono(Configuracion.TeclaInteractuar) or sePresiono(191) or sePresiono(201) then
                    activada = activarOpcion()
                end

                if not activada then
                    mostrarInterfaz(puntoActivo, opcionesActivas, indiceActivo)
                end
            else
                if punto then espera = 50 end
                puntoActivo = nil
                opcionesActivas = {}
                indiceActivo = 1
                ocultarInterfaz()
            end
        else
            puntoActivo = nil
            opcionesActivas = {}
            indiceActivo = 1
            ocultarInterfaz()
        end
        Wait(espera)
    end
end)

AddEventHandler('onResourceStop', function(recurso)
    if recurso == GetCurrentResourceName() then
        ocultarInterfaz()
    end
end)
