<div align="center">

# e-target

### Target de interacción visual para QBCore inspirado en FamilyRP

[![FiveM](https://img.shields.io/badge/FiveM-f7931e?style=for-the-badge&logo=fivem&logoColor=white)](#)
[![QBCore](https://img.shields.io/badge/QBCore-7657ff?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](#)

**e-target** es un sistema de interacción visual para **QBCore** diseñado para utilizar puntos contextuales mediante la tecla **E**.

Usá la **ruedita del mouse** para cambiar entre las opciones disponibles y presioná **E** para ejecutar la opción seleccionada.

Fue desarrollado buscando una interfaz simple, limpia y fácil de integrar, sin depender de otros sistemas de target.

</div>

---

## 📸 Vista previa

<table>
  <thead>
    <tr>
      <th align="center">Interacción contextual</th>
      <th align="center">Navegación entre opciones</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center">
        <img src="./exp/1.png" alt="Menú contextual de e-target" width="100%">
      </td>
      <td align="center">
        <img src="./exp/2.png" alt="Cambio de opción en e-target" width="100%">
      </td>
    </tr>
    <tr>
      <td>
        El punto aparece dentro del mundo y muestra las acciones disponibles.
      </td>
      <td>
        Usá la ruedita del mouse para recorrer las opciones y <strong>E</strong> para confirmar.
      </td>
    </tr>
  </tbody>
</table>

---

## 🎥 Showcase

<div align="center">

<a href="https://youtu.be/NtxfM-w393I">
  <img src="./exp/1.png" alt="Showcase de e-target" width="750">
</a>

<br><br>

<a href="https://youtu.be/NtxfM-w393I">
  <img src="https://img.shields.io/badge/▶_VER_SHOWCASE-YouTube-red?style=for-the-badge&logo=youtube&logoColor=white" alt="Ver showcase">
</a>

<br><br>

<sub>Hacé clic en la imagen o en el botón para ver e-target en funcionamiento.</sub>

</div>

---

## ✨ Características

- Interfaz visual simple y limpia.
- Navegación mediante la rueda del mouse.
- Interacción utilizando la tecla **E**.
- Compatible con **QBCore**.
- Soporte para eventos de cliente.
- Soporte para eventos de servidor.
- Soporte para comandos.
- Restricciones por trabajo.
- Restricciones por banda.
- Restricciones por objetos.
- Creación, actualización y eliminación dinámica de puntos mediante exports.
- Fácil integración con garages, bancos, trabajos, tiendas y otros sistemas.

---

## 📦 Instalación

Colocá la carpeta `e-target` dentro de los resources de tu servidor.

Después agregalo en tu `server.cfg`, preferentemente luego de `qb-core`:

```cfg
ensure qb-core
ensure e-target
```

La configuración principal se encuentra en:

```text
configuracion.lua
```

Ejemplo:

```lua
Configuracion.Habilitado = true
Configuracion.TeclaInteractuar = 38
Configuracion.DistanciaPredeterminada = 2.0
```

---

## 🧪 Prueba rápida

Dentro del servidor podés utilizar:

```text
/testetarget
```

El comando crea un punto de prueba frente a tu personaje con **tres opciones diferentes**.

Si volvés a ejecutar el comando, el punto de prueba será eliminado.

---

## 📍 Agregar un punto

Los puntos pueden registrarse desde cualquier recurso del lado del cliente utilizando el export `agregarPunto`.

### Ejemplo

```lua
exports['e-target']:agregarPunto({
    identificador = 'garage_central',
    titulo = 'Garage Central',
    subtitulo = 'Ruedita para elegir · E para abrir',

    coordenadas = vector3(215.80, -810.05, 30.73),
    distancia = 2.2,

    opciones = {
        {
            etiqueta = 'Ver mis vehículos',
            icono = 'fa-solid fa-car',
            tipoAccion = 'evento_cliente',
            accion = 'mi-garage:cliente:abrir',
            argumentos = 'central'
        },
        {
            etiqueta = 'Guardar vehículo',
            icono = 'fa-solid fa-square-parking',
            tipoAccion = 'evento_cliente',
            accion = 'mi-garage:cliente:guardar',
            argumentos = 'central'
        }
    }
})
```

---

## ⚡ Tipos de acciones

Actualmente una opción puede ejecutar tres tipos de acciones:

| Tipo | Descripción |
| --- | --- |
| `evento_cliente` | Ejecuta un evento del cliente. |
| `evento_servidor` | Ejecuta un evento del servidor. |
| `comando` | Ejecuta un comando. |

---

## 📤 Argumentos

Los argumentos se envían como un único valor.

Por ejemplo:

```lua
argumentos = 'central'
```

Si necesitás enviar múltiples datos, podés utilizar una tabla:

```lua
{
    etiqueta = 'Retirar vehículo',
    icono = 'fa-solid fa-key',
    tipoAccion = 'evento_servidor',
    accion = 'mi-garage:servidor:retirar',

    argumentos = {
        garage = 'central',
        patente = 'ABC123'
    }
}
```

---

## 🔒 Restricciones

Las opciones pueden restringirse según:

- Trabajo.
- Banda.
- Objetos requeridos.

---

### Restricción por trabajo

```lua
{
    etiqueta = 'Garage policial',
    icono = 'fa-solid fa-car-side',

    tipoAccion = 'evento_cliente',
    accion = 'policia:cliente:abrirGarage',

    trabajos = {
        police = 0,
        sheriff = 2
    }
}
```

En `trabajos`, el número representa el **grado mínimo requerido**.

Por ejemplo:

```lua
police = 0
```

Permite cualquier grado de `police`.

Mientras que:

```lua
sheriff = 2
```

Requiere grado **2 o superior**.

---

### Restricción por banda

Las bandas funcionan de la misma manera que los trabajos:

```lua
bandas = {
    ballas = 0,
    vagos = 2
}
```

El número representa el grado mínimo necesario dentro de la banda.

---

### Restricción por objetos

También podés exigir que el jugador tenga determinados objetos:

```lua
objetos = {
    'llave_garage'
}
```

Ejemplo completo:

```lua
{
    etiqueta = 'Garage policial',
    icono = 'fa-solid fa-car-side',

    tipoAccion = 'evento_cliente',
    accion = 'policia:cliente:abrirGarage',

    trabajos = {
        police = 0,
        sheriff = 2
    },

    objetos = {
        'llave_garage'
    }
}
```

Si se especifican múltiples objetos, el jugador deberá tener **todos los objetos requeridos** para que la opción esté disponible.

---

## 🧩 Exports

### Agregar un punto

```lua
exports['e-target']:agregarPunto(datos)
```

### Eliminar un punto

```lua
exports['e-target']:eliminarPunto(identificador)
```

### Actualizar las opciones de un punto

```lua
exports['e-target']:actualizarOpciones(identificador, opciones)
```

### Eliminar todos los puntos

```lua
exports['e-target']:limpiarPuntos()
```

---

## ♻️ Limpieza al reiniciar recursos

Si registrás puntos desde otro recurso, es recomendable eliminarlos cuando ese recurso se detenga.

Esto evita puntos duplicados o referencias innecesarias después de reinicios.

```lua
AddEventHandler('onResourceStop', function(recurso)
    if recurso ~= GetCurrentResourceName() then
        return
    end

    if GetResourceState('e-target') == 'started' then
        exports['e-target']:eliminarPunto('garage_central')
    end
end)
```

Si el recurso registra múltiples puntos, eliminá cada identificador correspondiente durante `onResourceStop`.

---

## 💡 Ejemplos de uso

`e-target` puede utilizarse para prácticamente cualquier sistema que necesite interacción contextual, por ejemplo:

- Garages.
- Bancos.
- Tiendas.
- Concesionarios.
- Trabajos.
- NPCs.
- Propiedades.
- Puertas.
- Almacenes.
- Menús administrativos.
- Sistemas policiales.
- Mecánicos.
- Puntos de teletransporte.

---

## ❤️ Inspiración

**e-target** está inspirado en el sistema de interacción utilizado por **FamilyRP**.

Este proyecto no busca atribuirse el trabajo original realizado por FamilyRP ni utilizar su código.

Su sistema fue tomado únicamente como **referencia e inspiración visual y funcional** durante el desarrollo de este recurso.

La implementación de `e-target` fue desarrollada de forma independiente y adaptada específicamente al ecosistema de **QBCore**.

El proyecto se publica como **open source** para que la comunidad pueda utilizarlo, modificarlo y adaptarlo a sus propios servidores.

---

## 📋 Información

| Dato | Información |
| --- | --- |
| Framework | QBCore |
| Recurso | e-target |
| Autor | Emanuel Nazareno Duarte (EM4NU3L69dll) |
| Licencia | MIT |
| Estado | Open Source |

---

<div align="center">

### e-target

Desarrollado por **Emanuel Nazareno Duarte (EM4NU3L69dll)**

</div>
