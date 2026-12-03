/* ==========================================================
   reservas.js — Página de reservas
   El formulario, las mesas y los mensajes ya están en el HTML.
   Aquí solo se valida la reserva y se pintan de rojo las
   mesas que quedan ocupadas.
   ========================================================== */

// Fecha de hoy en formato AAAA-MM-DD (para no permitir fechas pasadas)
function fechaDeHoy() {
    const hoy = new Date();
    const mes = String(hoy.getMonth() + 1).padStart(2, '0');
    const dia = String(hoy.getDate()).padStart(2, '0');
    return hoy.getFullYear() + '-' + mes + '-' + dia;
}

$('#fecha').min = fechaDeHoy();
$('#fecha').value = fechaDeHoy();


$('#formReserva').addEventListener('submit', (evento) => {
    evento.preventDefault();
    ocultar('#reservaOk', '#reservaNo');

    const personas = Number($('#personas').value);
    const asiento = sentarGrupo(personas, leerMesasLibres('#mesas'));

    if (!asiento) {
        mostrarMensaje(
            '#reservaNo',
            `No podemos sentar a ${personas} personas a esa hora sin mover a otros clientes. Prueba otra hora.`
        );
        return;
    }

    // Las mesas elegidas pasan de verde (libre) a rojo (ocupada)
    asiento.mesas.forEach((mesa) => {
        mesa.elemento.classList.remove('libre');
        mesa.elemento.classList.add('ocup');
    });

    const nombresMesas = asiento.mesas.map((mesa) => 'M' + mesa.id).join(' + ');
    const plural = asiento.mesas.length > 1;

    mostrarMensaje(
        '#reservaOk',
        `¡Reserva confirmada! ${plural ? 'Mesas' : 'Mesa'} ${nombresMesas} ` +
        `(${asiento.puestos} puestos${plural ? ', se juntan por estar una al lado de la otra' : ''}).`
    );
});
