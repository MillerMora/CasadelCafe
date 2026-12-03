/* ==========================================================
   app.js — Funciones compartidas por todas las páginas

   IMPORTANTE: todo el contenido (menú, productos, tablas,
   formularios, mensajes) está escrito en los archivos .html.
   Este archivo NO crea etiquetas; solo contiene:

     1. Atajos para seleccionar elementos
     2. Usuarios de prueba y sesión simulada (localStorage)
     3. Carrito (guardar productos y mostrar el contador)
     4. Menú de navegación según haya sesión o no
     5. Algoritmo para sentar grupos en las mesas
   ========================================================== */


/* ----------------------------------------------------------
   1. Atajos
   ---------------------------------------------------------- */
const $ = (selector) => document.querySelector(selector);
const $$ = (selector) => [...document.querySelectorAll(selector)];

// Cada página indica en <body data-raiz="..."> cómo volver a la carpeta principal
const RAIZ = document.body.dataset.raiz || '';

// 12000 -> "$12.000"
function dinero(valor) {
    return '$' + Math.round(valor).toLocaleString('es-CO');
}

// Muestra un mensaje que ya existe en el HTML (opcionalmente cambiando su texto)
function mostrarMensaje(selector, texto) {
    const elemento = $(selector);
    if (texto !== undefined) {
        elemento.textContent = texto;
    }
    elemento.classList.remove('d-none');
}

// Oculta uno o varios mensajes del HTML
function ocultar(...selectores) {
    selectores.forEach((selector) => $(selector).classList.add('d-none'));
}

// Leer y guardar datos en el navegador (localStorage)
function leer(clave, valorPorDefecto) {
    try {
        const dato = localStorage.getItem(clave);
        return dato === null ? valorPorDefecto : JSON.parse(dato);
    } catch (error) {
        return valorPorDefecto;
    }
}

function guardar(clave, valor) {
    localStorage.setItem(clave, JSON.stringify(valor));
}


/* ----------------------------------------------------------
   2. Usuarios de prueba y sesión simulada
   ---------------------------------------------------------- */
const USUARIOS_INICIALES = [
    { nombre: 'Admin',  apellido: 'Cafetería', correo: 'admin@cafeteria.test',  clave: 'Cafe1234!', rol: 'admin'   },
    { nombre: 'Ana',    apellido: 'Gómez',     correo: 'ana@cafeteria.test',    clave: 'Cafe1234!', rol: 'cajero'  },
    { nombre: 'Luis',   apellido: 'Pardo',     correo: 'luis@cafeteria.test',   clave: 'Cafe1234!', rol: 'cajero'  },
    { nombre: 'Marta',  apellido: 'Ruiz',      correo: 'marta@cafeteria.test',  clave: 'Cafe1234!', rol: 'barista' },
    { nombre: 'Laura',  apellido: 'Torres',    correo: 'laura@correo.test',     clave: 'Cafe1234!', rol: 'cliente' },
    { nombre: 'Carlos', apellido: 'Mejía',     correo: 'carlos@correo.test',    clave: 'Cafe1234!', rol: 'cliente' },
    { nombre: 'Sofía',  apellido: 'Herrera',   correo: 'sofia@correo.test',     clave: 'Cafe1234!', rol: 'cliente' },
    { nombre: 'Andrés', apellido: 'Cruz',      correo: 'andres@oficina.test',   clave: 'Cafe1234!', rol: 'cliente' }
];

// Devuelve la lista de usuarios; la primera vez guarda los de prueba
function obtenerUsuarios() {
    let usuarios = leer('usuarios', null);
    if (!usuarios) {
        usuarios = USUARIOS_INICIALES;
        guardar('usuarios', usuarios);
    }
    return usuarios;
}

// Devuelve el usuario que inició sesión (o null si nadie la ha iniciado)
function usuarioActual() {
    const sesion = leer('sesion', null);
    if (!sesion) {
        return null;
    }
    return obtenerUsuarios().find((u) => u.correo === sesion.correo) || null;
}

function salir() {
    localStorage.removeItem('sesion');
    location.href = RAIZ + 'index.html';
}


/* ----------------------------------------------------------
   3. Carrito
   ---------------------------------------------------------- */
function obtenerCarrito() {
    return leer('carrito', []);
}

function guardarCarrito(carrito) {
    guardar('carrito', carrito);
}

function contarProductosCarrito() {
    return obtenerCarrito().reduce((total, producto) => total + producto.cantidad, 0);
}


/* ----------------------------------------------------------
   4. Menú de navegación
   El menú completo ya está en el HTML. Aquí solo se muestran
   u ocultan algunas opciones según la sesión.
   ---------------------------------------------------------- */
function actualizarNavegacion() {
    const usuario = usuarioActual();
    const haySesion = usuario !== null;
    const esPersonal = haySesion && usuario.rol !== 'cliente';

    $('#contadorCarrito').textContent = contarProductosCarrito();

    $$('[data-sesion="si"]').forEach((el) => el.classList.toggle('d-none', !haySesion));
    $$('[data-sesion="no"]').forEach((el) => el.classList.toggle('d-none', haySesion));
    $$('[data-rol="staff"]').forEach((el) => el.classList.toggle('d-none', !esPersonal));

    if (haySesion) {
        $('#saludo').textContent = 'Hola, ' + usuario.nombre;
    }
}

// Botones "Salir"
$$('[data-accion="salir"]').forEach((boton) => {
    boton.addEventListener('click', (evento) => {
        evento.preventDefault();
        salir();
    });
});

actualizarNavegacion();


/* ----------------------------------------------------------
   5. Sentar un grupo sin sacar a nadie (usado en reservas y admin)
   Se sienta en UNA mesa (la más pequeña donde quepan) o, si no
   hay, en DOS mesas vecinas (la mesa 3 es vecina de la 4, etc.).
   ---------------------------------------------------------- */

// Lee del HTML las mesas que están libres dentro de un contenedor
// Cada mesa del HTML trae data-id y data-puestos
function leerMesasLibres(contenedor) {
    return $$(contenedor + ' .mesa.libre').map((elemento) => ({
        id: Number(elemento.dataset.id),
        puestos: Number(elemento.dataset.puestos),
        elemento: elemento
    }));
}

function sentarGrupo(personas, mesasLibres) {
    let mejor = null;

    // Opción 1: una sola mesa
    mesasLibres.forEach((mesa) => {
        const cabe = mesa.puestos >= personas;
        const esMasPequena = !mejor || mesa.puestos < mejor.puestos;
        if (cabe && esMasPequena) {
            mejor = { mesas: [mesa], puestos: mesa.puestos };
        }
    });
    if (mejor) {
        return mejor;
    }

    // Opción 2: dos mesas vecinas
    mesasLibres.forEach((a) => {
        mesasLibres.forEach((b) => {
            const sonVecinas = b.id === a.id + 1;
            const juntas = a.puestos + b.puestos;
            if (sonVecinas && juntas >= personas && (!mejor || juntas < mejor.puestos)) {
                mejor = { mesas: [a, b], puestos: juntas };
            }
        });
    });
    return mejor; // null si no se puede sentar
}
