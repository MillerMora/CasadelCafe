/* ==========================================================
   menu.js — Página de productos (index.html)
   Las tarjetas de producto ya están escritas en el HTML.
   Aquí solo hay dos cosas interactivas:
     1. Filtrar por categoría
     2. Agregar un producto al carrito
   ========================================================== */


/* ---------- 1. Filtro por categoría ---------- */
function filtrar(tipo) {
    // El botón activo se pinta naranja; los demás quedan con borde
    $$('[data-filtro]').forEach((boton) => {
        const esActivo = boton.dataset.filtro === tipo;
        boton.classList.toggle('btn-main', esActivo);
        boton.classList.toggle('btn-outline-secondary', !esActivo);
    });

    // Cada tarjeta trae data-tipo="bebida | postre | galleta | comida"
    $$('#productos [data-tipo]').forEach((tarjeta) => {
        const mostrar = tipo === 'todos' || tarjeta.dataset.tipo === tipo;
        tarjeta.classList.toggle('d-none', !mostrar);
    });
}

$$('[data-filtro]').forEach((boton) => {
    boton.addEventListener('click', () => filtrar(boton.dataset.filtro));
});


/* ---------- 2. Agregar al carrito ---------- */
function agregarAlCarrito(boton) {
    // Los datos del producto se leen de la propia tarjeta (HTML)
    const tarjeta = boton.closest('[data-id]');
    const id = tarjeta.dataset.id;
    const carrito = obtenerCarrito();
    const productoEnCarrito = carrito.find((p) => p.id === id);

    if (productoEnCarrito) {
        productoEnCarrito.cantidad++;
    } else {
        carrito.push({
            id: id,
            nombre: tarjeta.querySelector('h6').textContent,
            emoji: tarjeta.querySelector('.emoji').textContent,
            tipo: tarjeta.dataset.tipo,
            precio: Number(tarjeta.dataset.precio),
            entraEnCombo: tarjeta.dataset.combo !== 'no',
            cantidad: 1
        });
    }

    guardarCarrito(carrito);
    actualizarNavegacion();

    // Pequeño aviso en el mismo botón
    boton.textContent = '¡Agregado!';
    setTimeout(() => { boton.textContent = 'Agregar'; }, 800);
}

$$('[data-agregar]').forEach((boton) => {
    boton.addEventListener('click', () => agregarAlCarrito(boton));
});
