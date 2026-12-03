/* ==========================================================
   auth.js — Iniciar sesión, registrarse y recuperar contraseña
   (todo SIMULADO: los datos se guardan en el navegador)

   Los formularios y los cuadros de mensaje ya están en el HTML;
   aquí solo se leen los campos y se muestra u oculta el mensaje.
   ========================================================== */

function mostrarError(texto) {
    mostrarMensaje('#msgError', texto);
}


/* ---------- Registro ---------- */
const formRegistro = $('#formRegistro');

if (formRegistro) {
    formRegistro.addEventListener('submit', (evento) => {
        evento.preventDefault();
        ocultar('#msgError');

        const correo = $('#correo').value.trim().toLowerCase();
        const clave = $('#clave').value;
        const usuarios = obtenerUsuarios();

        if (clave.length < 8) {
            return mostrarError('La contraseña debe tener al menos 8 caracteres.');
        }
        if (clave !== $('#clave2').value) {
            return mostrarError('Las contraseñas no coinciden.');
        }
        if (usuarios.some((u) => u.correo === correo)) {
            return mostrarError('Ese correo ya está registrado.');
        }

        usuarios.push({
            nombre: $('#nombres').value.trim(),
            apellido: $('#apellidos').value.trim(),
            correo: correo,
            clave: clave,
            rol: 'cliente'
        });
        guardar('usuarios', usuarios);
        guardar('sesion', { correo: correo });   // al registrarse ya queda con la sesión iniciada

        location.href = RAIZ + 'index.html';
    });
}


/* ---------- Inicio de sesión ---------- */
const formLogin = $('#formLogin');

if (formLogin) {
    formLogin.addEventListener('submit', (evento) => {
        evento.preventDefault();
        ocultar('#msgError');

        const correo = $('#correo').value.trim().toLowerCase();
        const clave = $('#clave').value;
        const usuario = obtenerUsuarios().find((u) => u.correo === correo && u.clave === clave);

        if (!usuario) {
            return mostrarError('Correo o contraseña incorrectos.');
        }

        guardar('sesion', { correo: usuario.correo });

        // Los clientes van a la tienda; el personal, al panel de administración
        if (usuario.rol === 'cliente') {
            location.href = RAIZ + 'index.html';
        } else {
            location.href = RAIZ + 'views/admin.html';
        }
    });
}


/* ---------- Recuperar contraseña ---------- */
const formRecuperar = $('#formRecuperar');

if (formRecuperar) {
    formRecuperar.addEventListener('submit', (evento) => {
        evento.preventDefault();
        mostrarMensaje('#msgOk');   // el texto del mensaje ya está escrito en el HTML
    });
}
