/* ==========================================================
   admin.js — Panel de administración
   Todas las tablas, textos y mensajes están escritos en el HTML.
   Aquí solo hay acciones puntuales:
     - Dejar entrar solo al personal
     - ¿Cabe un grupo sin reserva?
     - Cancelar reservas, anular facturas, eliminar usuarios
     - Calcular el cambio con lo que hay en caja
   ========================================================== */


/* ---------- Acceso: solo personal autorizado ---------- */
const usuario = usuarioActual();
const esPersonal = usuario !== null && usuario.rol !== 'cliente';

$('#panelAdmin').classList.toggle('d-none', !esPersonal);
$('#sinAcceso').classList.toggle('d-none', esPersonal);


/* ---------- Mesas: ¿cabe un grupo sin reserva? ---------- */
$('#btnGrupo').addEventListener('click', () => {
    ocultar('#grupoOk', '#grupoNo');

    const personas = Number($('#personasGrupo').value);
    if (personas < 1) {
        return;
    }

    const asiento = sentarGrupo(personas, leerMesasLibres('#tab-mesas'));

    if (asiento) {
        const nombresMesas = asiento.mesas.map((mesa) => 'M' + mesa.id).join(' + ');
        mostrarMensaje('#grupoOk', `Sentar en ${nombresMesas} (${asiento.puestos} puestos)`);
    } else {
        mostrarMensaje('#grupoNo');
    }
});


/* ---------- Botones de las tablas (un solo "escuchador" para todos) ---------- */
document.addEventListener('click', (evento) => {
    const boton = evento.target.closest('[data-accion]');
    if (!boton) {
        return;
    }

    const fila = boton.closest('tr');

    if (boton.dataset.accion === 'cancelar') {
        cancelarReserva(fila, boton);
    }
    if (boton.dataset.accion === 'anular') {
        anularFactura(fila, boton);
    }
    if (boton.dataset.accion === 'eliminar') {
        fila.remove();
    }
});

function cancelarReserva(fila, boton) {
    fila.querySelector('.estado').textContent = 'cancelada';
    boton.remove();
}

function anularFactura(fila, boton) {
    const estado = fila.querySelector('.estado');
    estado.textContent = 'anulada';
    estado.classList.replace('bg-success', 'bg-secondary');
    boton.remove();

    // Alerta: anular una factura que ya estaba pagada en efectivo
    if (fila.dataset.pago === 'efectivo') {
        agregarAlerta(`${fila.dataset.empleado} anuló ${fila.dataset.numero}, que ya estaba pagada en efectivo.`);
    }
}

// Copia la plantilla <template id="plantillaAlerta"> del HTML y le pone el texto
function agregarAlerta(texto) {
    const alerta = $('#plantillaAlerta').content.cloneNode(true);
    alerta.querySelector('.texto').textContent = texto;
    $('#listaAlertas').appendChild(alerta);
    ocultar('#sinAlertas');
}


/* ---------- Caja y cambio ---------- */

// Lee los billetes y monedas de la tabla de caja del HTML: [[valor, cantidad], ...]
function leerCaja() {
    return $$('#tablaCaja tr[data-valor]').map((fila) => [
        Number(fila.dataset.valor),
        Number(fila.cells[1].textContent)
    ]);
}

// Cambio con la MENOR cantidad de piezas, usando solo lo que hay en caja
// (programación dinámica; todo se maneja en "unidades" de $50)
function calcularCambio(monto, caja) {
    const UNIDAD = 50;
    const objetivo = monto / UNIDAD;

    // Una entrada por cada pieza física disponible
    const piezas = [];
    caja.forEach(([valor, cantidad]) => {
        for (let i = 0; i < cantidad; i++) {
            piezas.push(valor / UNIDAD);
        }
    });

    const INFINITO = 1e9;
    const minimo = Array(objetivo + 1).fill(INFINITO);   // mínimo de piezas para cada suma
    const usada = piezas.map(() => new Uint8Array(objetivo + 1));
    minimo[0] = 0;

    piezas.forEach((valor, k) => {
        for (let suma = objetivo; suma >= valor; suma--) {
            if (minimo[suma - valor] + 1 < minimo[suma]) {
                minimo[suma] = minimo[suma - valor] + 1;
                usada[k][suma] = 1;
            }
        }
    });

    if (minimo[objetivo] >= INFINITO) {
        return null;   // no alcanza con lo que hay en caja
    }

    // Reconstruir qué piezas se usaron
    const resultado = {};
    let suma = objetivo;
    for (let k = piezas.length - 1; k >= 0; k--) {
        if (usada[k][suma]) {
            const valorReal = piezas[k] * UNIDAD;
            resultado[valorReal] = (resultado[valorReal] || 0) + 1;
            suma -= piezas[k];
        }
    }
    return resultado;
}

$('#btnCambio').addEventListener('click', () => {
    ocultar('#cambioOk', '#cambioNo', '#cambioInvalido');

    const total = Number($('#totalCambio').value);
    const recibido = Number($('#recibidoCambio').value);

    // Montos válidos: múltiplos de $50 y recibido >= total
    if (!total || recibido < total || total % 50 || recibido % 50) {
        mostrarMensaje('#cambioInvalido');
        return;
    }

    const cambio = recibido - total;
    const piezas = cambio > 0 ? calcularCambio(cambio, leerCaja()) : {};

    if (piezas === null) {
        mostrarMensaje('#cambioNo');
        return;
    }

    const detalle = Object.entries(piezas)
        .sort((a, b) => b[0] - a[0])
        .map(([valor, cantidad]) => `${cantidad} × ${dinero(valor)}`)
        .join(' + ');

    mostrarMensaje('#cambioOk', `Cambio ${dinero(cambio)}: ${detalle || 'sin cambio'}`);
});
