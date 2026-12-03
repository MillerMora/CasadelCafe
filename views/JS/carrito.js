/* ==========================================================
   carrito.js — Página del carrito
   La tabla, los totales y los mensajes ya están en el HTML.
   Las filas de productos usan la plantilla <template id="plantillaFila">
   que también está en el HTML: aquí solo se copia y se rellena.
   ========================================================== */

const PRECIO_COMBO = 12000;   // bebida + postre


/* ---------- Cálculo de totales y descuentos ---------- */
function calcularTotales(carrito) {
    // Lista con una entrada por cada unidad comprada
    const unidades = [];
    carrito.forEach((producto) => {
        for (let i = 0; i < producto.cantidad; i++) {
            unidades.push(producto);
        }
    });

    const subtotal = unidades.reduce((suma, p) => suma + p.precio, 0);

    // Combo: cada bebida + postre (los más caros primero) cuesta $12.000, si así sale más barato
    const bebidas = unidades.filter((p) => p.tipo === 'bebida' && p.entraEnCombo)
        .map((p) => p.precio).sort((a, b) => b - a);
    const postres = unidades.filter((p) => p.tipo === 'postre')
        .map((p) => p.precio).sort((a, b) => b - a);

    let descuentoCombo = 0;
    for (let i = 0; i < Math.min(bebidas.length, postres.length); i++) {
        const sumaPareja = bebidas[i] + postres[i];
        if (sumaPareja > PRECIO_COMBO) {
            descuentoCombo += sumaPareja - PRECIO_COMBO;
        }
    }

    // Promo galleta: más de $30.000, con al menos una galleta y algo más que galletas -> 15 %
    const hayGalleta = unidades.some((p) => p.tipo === 'galleta');
    const hayOtroProducto = unidades.some((p) => p.tipo !== 'galleta');
    let descuentoGalleta = 0;
    if (subtotal > 30000 && hayGalleta && hayOtroProducto) {
        descuentoGalleta = Math.floor((subtotal - descuentoCombo) * 0.15);
    }

    return {
        subtotal: subtotal,
        descuentoCombo: descuentoCombo,
        descuentoGalleta: descuentoGalleta,
        total: subtotal - descuentoCombo - descuentoGalleta
    };
}


/* ---------- Mostrar el carrito ---------- */
function mostrarCarrito() {
    const carrito = obtenerCarrito();
    const totales = calcularTotales(carrito);
    const cuerpoTabla = $('#items');

    // Mensaje de carrito vacío o tabla, según corresponda
    $('#vacio').classList.toggle('d-none', carrito.length > 0);
    $('#tabla').classList.toggle('d-none', carrito.length === 0);
    $('#resultadoDividir').classList.add('d-none');

    // Una fila por producto, copiada de la plantilla del HTML
    cuerpoTabla.innerHTML = '';
    carrito.forEach((producto) => {
        const fila = $('#plantillaFila').content.cloneNode(true);

        fila.querySelector('.producto').textContent = producto.emoji + ' ' + producto.nombre;
        fila.querySelector('.precio').textContent = dinero(producto.precio);
        fila.querySelector('.cantidad').textContent = producto.cantidad;
        fila.querySelector('.subtotal').textContent = dinero(producto.precio * producto.cantidad);

        fila.querySelector('[data-cambio="-1"]').addEventListener('click', () => cambiarCantidad(producto.id, -1));
        fila.querySelector('[data-cambio="1"]').addEventListener('click', () => cambiarCantidad(producto.id, 1));
        fila.querySelector('[data-quitar]').addEventListener('click', () => quitarProducto(producto.id));

        cuerpoTabla.appendChild(fila);
    });

    // Totales (los elementos ya existen en el HTML)
    $('#subtotal').textContent = dinero(totales.subtotal);
    $('#total').textContent = dinero(totales.total);

    $('#filaCombo').classList.toggle('d-none', totales.descuentoCombo === 0);
    $('#montoCombo').textContent = dinero(totales.descuentoCombo);

    $('#filaGalleta').classList.toggle('d-none', totales.descuentoGalleta === 0);
    $('#montoGalleta').textContent = dinero(totales.descuentoGalleta);

    $('#btnPagar').disabled = carrito.length === 0;
    actualizarNavegacion();
}

function cambiarCantidad(id, cambio) {
    const carrito = obtenerCarrito();
    const producto = carrito.find((p) => p.id === id);
    producto.cantidad += cambio;

    // Si la cantidad llega a 0, el producto sale del carrito
    guardarCarrito(carrito.filter((p) => p.cantidad > 0));
    mostrarCarrito();
}

function quitarProducto(id) {
    guardarCarrito(obtenerCarrito().filter((p) => p.id !== id));
    mostrarCarrito();
}


/* ---------- Hacer el pedido ---------- */
$('#btnPagar').addEventListener('click', () => {
    guardarCarrito([]);
    mostrarCarrito();
    mostrarMensaje('#pedidoOk');
});


/* ---------- Dividir la cuenta en partes iguales ---------- */
// Reparte el total en pesos enteros: nadie paga centavos y la suma es exacta
function repartirEnPartesIguales(total, personas) {
    const base = Math.floor(total / personas);
    const sobrante = total - base * personas;
    const partes = [];
    for (let i = 0; i < personas; i++) {
        partes.push(i < sobrante ? base + 1 : base);
    }
    return partes;
}

$('#btnDividir').addEventListener('click', () => {
    ocultar('#errorDividir', '#resultadoDividir');

    const nombres = $('#nombresDividir').value
        .split(',')
        .map((nombre) => nombre.trim())
        .filter((nombre) => nombre !== '');

    if (nombres.length < 2) {
        mostrarMensaje('#errorDividir');
        return;
    }

    const total = calcularTotales(obtenerCarrito()).total;
    const partes = repartirEnPartesIguales(total, nombres.length);
    const cuerpo = $('#filasDividir');

    cuerpo.innerHTML = '';
    nombres.forEach((nombre, i) => {
        const fila = $('#plantillaPersona').content.cloneNode(true);
        fila.querySelector('.persona').textContent = nombre;
        fila.querySelector('.paga').textContent = dinero(partes[i]);
        cuerpo.appendChild(fila);
    });

    $('#notaDividir').textContent =
        `La suma (${dinero(partes.reduce((a, b) => a + b, 0))}) coincide exactamente con el total ${dinero(total)}.`;
    mostrarMensaje('#resultadoDividir');
});


mostrarCarrito();
