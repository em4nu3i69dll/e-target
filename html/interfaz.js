(() => {
    const contenedor = document.createElement('div');
    contenedor.id = 'interaccion-flotante';

    const opciones = document.createElement('div');
    opciones.id = 'opciones-interaccion';
    opciones.className = 'lista-opciones';
    contenedor.appendChild(opciones);
    document.body.appendChild(contenedor);

    const enlace = document.createElement('div');
    enlace.id = 'enlace-interaccion';
    document.body.appendChild(enlace);

    const origen = document.createElement('div');
    origen.id = 'origen-interaccion';
    document.body.appendChild(origen);

    const nodosOpciones = new Map();
    let estabaVisible = false;
    let cuadroAnimacion = 0;

    function distanciaConSigno(indice, seleccionado, total) {
        const distancia = indice - seleccionado;
        const mitad = Math.floor(total / 2);
        if (distancia > mitad) return distancia - total;
        if (distancia < -mitad) return distancia + total;
        return distancia;
    }

    function profundidadPara(total) {
        if (total <= 1) return 0;
        if (total <= 3) return 1;
        return 2;
    }

    function normalizarOpciones(valor) {
        if (valor == null) return [];
        if (Array.isArray(valor)) return valor;
        if (typeof valor !== 'object') return [];

        const claves = Object.keys(valor).filter((clave) => /^\d+$/.test(clave));
        claves.sort((a, b) => Number(a) - Number(b));
        return claves.map((clave) => valor[clave]);
    }

    function posicionarOpcion(elemento, activa, distancia) {
        const separacion = 53;
        const desplazamientoVertical = distancia * separacion;
        const desplazamientoHorizontal = activa ? 7 : -(Math.abs(distancia) * 18);
        elemento.style.transform = `translate(calc(-50% + ${desplazamientoHorizontal}px), calc(-50% + ${desplazamientoVertical}px))`;
    }

    function crearOpcion() {
        const opcion = document.createElement('div');
        const contenedorIcono = document.createElement('span');
        const icono = document.createElement('i');
        const etiqueta = document.createElement('span');

        contenedorIcono.className = 'icono-opcion';
        etiqueta.className = 'etiqueta-opcion';
        contenedorIcono.appendChild(icono);
        opcion.append(contenedorIcono, etiqueta);

        return { opcion, icono, etiqueta };
    }

    function renderizarOpciones(opcionesRecibidas, seleccionado) {
        const lista = normalizarOpciones(opcionesRecibidas);
        const total = lista.length;

        if (total === 0) {
            nodosOpciones.forEach((nodo) => nodo.opcion.remove());
            nodosOpciones.clear();
            contenedor.removeAttribute('data-profundidad');
            return;
        }

        contenedor.dataset.profundidad = String(profundidadPara(total));
        const clavesVisibles = new Set();

        for (let posicion = 0; posicion < total; posicion += 1) {
            const indice = posicion + 1;
            const distancia = distanciaConSigno(indice, seleccionado, total);
            if (Math.abs(distancia) > profundidadPara(total)) continue;

            const clave = String(indice);
            clavesVisibles.add(clave);

            let nodo = nodosOpciones.get(clave);
            if (!nodo) {
                nodo = crearOpcion();
                opciones.appendChild(nodo.opcion);
                nodosOpciones.set(clave, nodo);
            }

            const activa = indice === seleccionado;
            const clases = [
                'opcion-interaccion',
                activa ? 'activa' : 'inactiva',
                `distancia-${Math.abs(distancia)}`,
                distancia < 0 ? 'arriba' : '',
                distancia > 0 ? 'abajo' : ''
            ].filter(Boolean);

            const datos = lista[posicion] || {};
            const texto = datos.etiqueta || `Opción ${indice}`;
            nodo.opcion.className = clases.join(' ');
            nodo.icono.className = datos.icono || 'fa-solid fa-circle';
            nodo.etiqueta.textContent = texto;
            nodo.etiqueta.title = texto;
            posicionarOpcion(nodo.opcion, activa, distancia);
        }

        nodosOpciones.forEach((nodo, clave) => {
            if (!clavesVisibles.has(clave)) {
                nodo.opcion.remove();
                nodosOpciones.delete(clave);
            }
        });
    }

    function ocultar() {
        if (cuadroAnimacion) {
            window.cancelAnimationFrame(cuadroAnimacion);
            cuadroAnimacion = 0;
        }

        document.documentElement.classList.remove('interaccion-abierta');
        document.body.classList.remove('interaccion-abierta');
        contenedor.classList.remove('visible', 'aparecer', 'antes-de-mostrar');
        enlace.classList.remove('visible', 'aparecer');
        origen.classList.remove('visible');
        estabaVisible = false;
    }

    function posicionar(datos) {
        if (!datos.tieneAncla) {
            contenedor.classList.remove('anclada');
            contenedor.style.left = '50%';
            contenedor.style.top = '80%';
            enlace.classList.remove('visible');
            origen.classList.remove('visible');
            return;
        }

        const anclaX = Number(datos.anclaX || 0.5);
        const anclaY = Number(datos.anclaY || 0.5);
        const origenX = Number(datos.origenX || 0.5);
        const origenY = Number(datos.origenY || 0.5);
        const destinoX = anclaX * window.innerWidth;
        const destinoY = anclaY * window.innerHeight;
        const inicioX = origenX * window.innerWidth;
        const inicioY = origenY * window.innerHeight;
        const diferenciaX = destinoX - inicioX;
        const diferenciaY = destinoY - inicioY;
        const longitud = Math.max(18, Math.hypot(diferenciaX, diferenciaY));
        const angulo = Math.atan2(diferenciaY, diferenciaX) * (180 / Math.PI);

        contenedor.classList.add('anclada');
        contenedor.style.left = `${anclaX * 100}%`;
        contenedor.style.top = `${anclaY * 100}%`;
        origen.style.left = `${inicioX}px`;
        origen.style.top = `${inicioY}px`;
        enlace.style.left = `${inicioX}px`;
        enlace.style.top = `${inicioY}px`;
        enlace.style.width = `${longitud}px`;
        enlace.style.transform = `rotate(${angulo}deg)`;
        enlace.classList.add('visible');
        origen.classList.add('visible');
    }

    function mostrar(datos) {
        document.documentElement.classList.add('interaccion-abierta');
        document.body.classList.add('interaccion-abierta');

        const opcionesRecibidas = normalizarOpciones(datos.opciones);
        const seleccionado = Math.min(Math.max(Number(datos.seleccionado) || 1, 1), opcionesRecibidas.length || 1);

        posicionar(datos);
        renderizarOpciones(opcionesRecibidas, seleccionado);

        if (!estabaVisible) {
            contenedor.classList.add('antes-de-mostrar');
            cuadroAnimacion = window.requestAnimationFrame(() => {
                cuadroAnimacion = window.requestAnimationFrame(() => {
                    contenedor.classList.remove('antes-de-mostrar');
                    contenedor.classList.add('visible', 'aparecer');
                    enlace.classList.add('aparecer');
                    window.setTimeout(() => {
                        contenedor.classList.remove('aparecer');
                        enlace.classList.remove('aparecer');
                    }, 260);
                    cuadroAnimacion = 0;
                });
            });
        } else {
            contenedor.classList.add('visible');
        }

        estabaVisible = true;
    }

    window.addEventListener('message', (evento) => {
        const datos = evento.data || {};
        if (datos.accion !== 'interaccion:actualizar') return;
        if (datos.visible) {
            mostrar(datos);
        } else {
            ocultar();
        }
    });
})();
