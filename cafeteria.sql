
DROP DATABASE IF EXISTS cafeteria;
CREATE DATABASE cafeteria CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cafeteria;


CREATE TABLE roles (
  id          TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(30)  NOT NULL UNIQUE,
  descripcion VARCHAR(150) NULL
) ENGINE=InnoDB;

CREATE TABLE usuarios (
  id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  rol_id              TINYINT UNSIGNED NOT NULL,
  nombre              VARCHAR(100) NOT NULL,
  email               VARCHAR(150) NOT NULL UNIQUE,
  password_hash       VARCHAR(255) NOT NULL,
  telefono            VARCHAR(20)  NULL,
  fecha_nacimiento    DATE         NULL,
  es_empleado_vecino  BOOLEAN      NOT NULL DEFAULT 0,
  activo              BOOLEAN      NOT NULL DEFAULT 1,
  creado_en           TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (rol_id) REFERENCES roles(id)
) ENGINE=InnoDB;


CREATE TABLE productos (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(100) NOT NULL UNIQUE,
  descripcion   VARCHAR(255) NULL,
  tipo          ENUM('bebida','postre','galleta','comida') NOT NULL,
  es_cafe       BOOLEAN NOT NULL DEFAULT 0,
  aplica_combo  BOOLEAN NOT NULL DEFAULT 1,
  precio_base   INT UNSIGNED NOT NULL,
  costo         INT UNSIGNED NOT NULL DEFAULT 0,
  disponible    BOOLEAN NOT NULL DEFAULT 1,
  creado_en     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE ingredientes (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(80) NOT NULL UNIQUE,
  unidad        ENUM('g','ml','unidad') NOT NULL,
  stock_actual  DECIMAL(12,2) NOT NULL DEFAULT 0,
  stock_minimo  DECIMAL(12,2) NOT NULL DEFAULT 0,
  CONSTRAINT ck_ing_stock CHECK (stock_actual >= 0)
) ENGINE=InnoDB;

CREATE TABLE recetas (
  producto_id     INT UNSIGNED NOT NULL,
  ingrediente_id  INT UNSIGNED NOT NULL,
  cantidad        DECIMAL(10,2) NOT NULL,
  opcional        BOOLEAN NOT NULL DEFAULT 0,   
  PRIMARY KEY (producto_id, ingrediente_id),
  CONSTRAINT fk_rec_prod FOREIGN KEY (producto_id)    REFERENCES productos(id),
  CONSTRAINT fk_rec_ing  FOREIGN KEY (ingrediente_id) REFERENCES ingredientes(id),
  CONSTRAINT ck_rec_cant CHECK (cantidad > 0)
) ENGINE=InnoDB;


CREATE TABLE combos (
  id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre   VARCHAR(80) NOT NULL,
  precio   INT UNSIGNED NOT NULL,
  tipo_1   ENUM('bebida','postre','galleta','comida') NOT NULL,
  tipo_2   ENUM('bebida','postre','galleta','comida') NOT NULL,
  activo   BOOLEAN NOT NULL DEFAULT 1
) ENGINE=InnoDB;


CREATE TABLE festivos (
  fecha   DATE PRIMARY KEY,
  nombre  VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE calendario (
  fecha            DATE PRIMARY KEY,
  dia_semana       TINYINT NOT NULL,           
  abierto          BOOLEAN NOT NULL,
  es_festivo       BOOLEAN NOT NULL,
  dia_abierto_idx  INT NOT NULL,
  INDEX idx_cal_idx (dia_abierto_idx)
) ENGINE=InnoDB;

CREATE TABLE reglas_precio (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(80) NOT NULL,
  ajuste_pct  DECIMAL(5,2) NOT NULL,
  mes         TINYINT NULL,
  dia_desde   TINYINT NULL,
  dia_hasta   TINYINT NULL,
  hora_desde  TIME NULL,       
  hora_hasta  TIME NULL,       
  activa      BOOLEAN NOT NULL DEFAULT 1
) ENGINE=InnoDB;


CREATE TABLE descuentos (
  id                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  codigo            VARCHAR(30) NOT NULL UNIQUE,
  nombre            VARCHAR(100) NOT NULL,
  tipo              ENUM('promo_galleta','fidelidad','cumpleanos','empleado','hora_feliz','segunda_bebida') NOT NULL,
  porcentaje        DECIMAL(5,2) NOT NULL,
  exclusivo         BOOLEAN NOT NULL DEFAULT 0,
  grupo_combinable  VARCHAR(30) NULL,
  tope_grupo_pct    DECIMAL(5,2) NULL,
  monto_minimo      INT UNSIGNED NULL,
  dia_semana        TINYINT NULL,       
  hora_desde        TIME NULL,
  hora_hasta        TIME NULL,
  activo            BOOLEAN NOT NULL DEFAULT 1,
  CONSTRAINT ck_desc_pct CHECK (porcentaje > 0 AND porcentaje <= 100)
) ENGINE=InnoDB;

CREATE TABLE cupones (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id    INT UNSIGNED NOT NULL,
  descuento_id  INT UNSIGNED NOT NULL,
  codigo        VARCHAR(40) NOT NULL UNIQUE,
  valido_desde  DATE NOT NULL,
  valido_hasta  DATE NOT NULL,
  usado         BOOLEAN NOT NULL DEFAULT 0,
  usado_en      DATETIME NULL,
  CONSTRAINT fk_cup_usr  FOREIGN KEY (usuario_id)   REFERENCES usuarios(id),
  CONSTRAINT fk_cup_desc FOREIGN KEY (descuento_id) REFERENCES descuentos(id),
  CONSTRAINT ck_cup_fechas CHECK (valido_hasta >= valido_desde)
) ENGINE=InnoDB;


CREATE TABLE mesas (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero     VARCHAR(10) NOT NULL UNIQUE,
  capacidad  TINYINT UNSIGNED NOT NULL,
  zona       VARCHAR(30) NULL,
  activa     BOOLEAN NOT NULL DEFAULT 1,
  CONSTRAINT ck_mesa_cap CHECK (capacidad > 0)
) ENGINE=InnoDB;


CREATE TABLE mesas_adyacentes (
  mesa_a  INT UNSIGNED NOT NULL,
  mesa_b  INT UNSIGNED NOT NULL,
  PRIMARY KEY (mesa_a, mesa_b),
  CONSTRAINT fk_ady_a FOREIGN KEY (mesa_a) REFERENCES mesas(id),
  CONSTRAINT fk_ady_b FOREIGN KEY (mesa_b) REFERENCES mesas(id),
  CONSTRAINT ck_ady_orden CHECK (mesa_a < mesa_b)
) ENGINE=InnoDB;

CREATE TABLE reservas (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id       INT UNSIGNED NULL,
  nombre_contacto  VARCHAR(100) NOT NULL,
  telefono         VARCHAR(20) NULL,
  personas         TINYINT UNSIGNED NOT NULL,
  fecha_hora       DATETIME NOT NULL,
  duracion_min     SMALLINT UNSIGNED NOT NULL DEFAULT 90,
  estado           ENUM('pendiente','confirmada','cumplida','cancelada','no_asistio') NOT NULL DEFAULT 'pendiente',
  notas            VARCHAR(255) NULL,
  creado_en        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_res_usr FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
  INDEX idx_res_fecha (fecha_hora)
) ENGINE=InnoDB;

CREATE TABLE reserva_mesas (
  reserva_id  INT UNSIGNED NOT NULL,
  mesa_id     INT UNSIGNED NOT NULL,
  PRIMARY KEY (reserva_id, mesa_id),
  CONSTRAINT fk_rm_res  FOREIGN KEY (reserva_id) REFERENCES reservas(id),
  CONSTRAINT fk_rm_mesa FOREIGN KEY (mesa_id)    REFERENCES mesas(id)
) ENGINE=InnoDB;


CREATE TABLE cajas (
  id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre  VARCHAR(50) NOT NULL
) ENGINE=InnoDB;


CREATE TABLE caja_denominaciones (
  caja_id   INT UNSIGNED NOT NULL,
  valor     INT UNSIGNED NOT NULL,
  tipo      ENUM('billete','moneda') NOT NULL,
  cantidad  INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (caja_id, valor, tipo),
  CONSTRAINT fk_cd_caja FOREIGN KEY (caja_id) REFERENCES cajas(id)
) ENGINE=InnoDB;

CREATE TABLE carritos (
  id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id     INT UNSIGNED NULL,
  token          VARCHAR(64) NULL UNIQUE,     
  estado         ENUM('activo','convertido','abandonado') NOT NULL DEFAULT 'activo',
  creado_en      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_car_usr FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE carrito_items (
  id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  carrito_id   INT UNSIGNED NOT NULL,
  producto_id  INT UNSIGNED NOT NULL,
  cantidad     INT UNSIGNED NOT NULL DEFAULT 1,
  nota         VARCHAR(150) NULL,
  UNIQUE KEY uq_car_prod (carrito_id, producto_id),
  CONSTRAINT fk_ci_car  FOREIGN KEY (carrito_id)  REFERENCES carritos(id) ON DELETE CASCADE,
  CONSTRAINT fk_ci_prod FOREIGN KEY (producto_id) REFERENCES productos(id),
  CONSTRAINT ck_ci_cant CHECK (cantidad > 0)
) ENGINE=InnoDB;

CREATE TABLE pedidos (
  id                 INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  cliente_id         INT UNSIGNED NULL,         
  empleado_id        INT UNSIGNED NULL,         
  carrito_id         INT UNSIGNED NULL,
  tipo               ENUM('mesa','domicilio','llevar') NOT NULL,
  estado             ENUM('pendiente','en_preparacion','listo','entregado','cancelado') NOT NULL DEFAULT 'pendiente',
  direccion_entrega  VARCHAR(200) NULL,
  telefono_contacto  VARCHAR(20) NULL,
  creado_en          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  subtotal           INT UNSIGNED NOT NULL DEFAULT 0,
  descuento_total    INT UNSIGNED NOT NULL DEFAULT 0,
  total              INT UNSIGNED NOT NULL DEFAULT 0,
  notas              VARCHAR(255) NULL,
  CONSTRAINT fk_ped_cli FOREIGN KEY (cliente_id)  REFERENCES usuarios(id),
  CONSTRAINT fk_ped_emp FOREIGN KEY (empleado_id) REFERENCES usuarios(id),
  CONSTRAINT fk_ped_car FOREIGN KEY (carrito_id)  REFERENCES carritos(id),
  CONSTRAINT ck_ped_dom CHECK (tipo <> 'domicilio' OR direccion_entrega IS NOT NULL),
  INDEX idx_ped_creado (creado_en),
  INDEX idx_ped_estado (estado, creado_en)
) ENGINE=InnoDB;

CREATE TABLE pedido_items (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pedido_id        INT UNSIGNED NOT NULL,
  producto_id      INT UNSIGNED NOT NULL,
  cantidad         INT UNSIGNED NOT NULL,
  precio_base      INT UNSIGNED NOT NULL,
  ajuste_pct       DECIMAL(6,2) NOT NULL DEFAULT 0,
  precio_unitario  INT UNSIGNED NOT NULL,
  costo_unitario   INT UNSIGNED NOT NULL DEFAULT 0,
  nota             VARCHAR(150) NULL,
  CONSTRAINT fk_pi_ped  FOREIGN KEY (pedido_id)   REFERENCES pedidos(id) ON DELETE CASCADE,
  CONSTRAINT fk_pi_prod FOREIGN KEY (producto_id) REFERENCES productos(id),
  CONSTRAINT ck_pi_cant CHECK (cantidad > 0),
  INDEX idx_pi_prod (producto_id)
) ENGINE=InnoDB;

CREATE TABLE pedido_combos (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pedido_id     INT UNSIGNED NOT NULL,
  combo_id      INT UNSIGNED NOT NULL,
  cantidad      INT UNSIGNED NOT NULL,
  precio_combo  INT UNSIGNED NOT NULL,
  ahorro        INT UNSIGNED NOT NULL,
  CONSTRAINT fk_pc_ped   FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
  CONSTRAINT fk_pc_combo FOREIGN KEY (combo_id)  REFERENCES combos(id)
) ENGINE=InnoDB;

CREATE TABLE pedido_descuentos (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pedido_id     INT UNSIGNED NOT NULL,
  descuento_id  INT UNSIGNED NULL,
  cupon_id      INT UNSIGNED NULL,
  concepto      VARCHAR(120) NOT NULL,
  porcentaje    DECIMAL(5,2) NULL,
  monto         INT UNSIGNED NOT NULL,
  CONSTRAINT fk_pd_ped  FOREIGN KEY (pedido_id)    REFERENCES pedidos(id) ON DELETE CASCADE,
  CONSTRAINT fk_pd_desc FOREIGN KEY (descuento_id) REFERENCES descuentos(id),
  CONSTRAINT fk_pd_cup  FOREIGN KEY (cupon_id)     REFERENCES cupones(id)
) ENGINE=InnoDB;


CREATE TABLE asignacion_mesas (
  id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pedido_id      INT UNSIGNED NULL,
  reserva_id     INT UNSIGNED NULL,
  mesa_id        INT UNSIGNED NOT NULL,
  ocupada_desde  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  liberada_en    DATETIME NULL,
  CONSTRAINT fk_am_ped  FOREIGN KEY (pedido_id)  REFERENCES pedidos(id),
  CONSTRAINT fk_am_res  FOREIGN KEY (reserva_id) REFERENCES reservas(id),
  CONSTRAINT fk_am_mesa FOREIGN KEY (mesa_id)    REFERENCES mesas(id),
  CONSTRAINT ck_am_origen CHECK (pedido_id IS NOT NULL OR reserva_id IS NOT NULL),
  INDEX idx_am_abiertas (mesa_id, liberada_en)
) ENGINE=InnoDB;

CREATE TABLE comensales (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pedido_id   INT UNSIGNED NOT NULL,
  alias       VARCHAR(60) NOT NULL,
  usuario_id  INT UNSIGNED NULL,
  CONSTRAINT fk_com_ped FOREIGN KEY (pedido_id)  REFERENCES pedidos(id) ON DELETE CASCADE,
  CONSTRAINT fk_com_usr FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE item_asignaciones (
  item_id      INT UNSIGNED NOT NULL,
  comensal_id  INT UNSIGNED NOT NULL,
  partes       TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (item_id, comensal_id),
  CONSTRAINT fk_ia_item FOREIGN KEY (item_id)     REFERENCES pedido_items(id) ON DELETE CASCADE,
  CONSTRAINT fk_ia_com  FOREIGN KEY (comensal_id) REFERENCES comensales(id)   ON DELETE CASCADE,
  CONSTRAINT ck_ia_partes CHECK (partes > 0)
) ENGINE=InnoDB;

CREATE TABLE facturas (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pedido_id        INT UNSIGNED NOT NULL UNIQUE,
  numero           VARCHAR(20) NOT NULL UNIQUE,
  empleado_id      INT UNSIGNED NULL,
  subtotal         INT UNSIGNED NOT NULL,
  descuento_total  INT UNSIGNED NOT NULL DEFAULT 0,
  total            INT UNSIGNED NOT NULL,
  estado           ENUM('emitida','pagada','anulada') NOT NULL DEFAULT 'emitida',
  emitida_en       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_fac_ped FOREIGN KEY (pedido_id)  REFERENCES pedidos(id),
  CONSTRAINT fk_fac_emp FOREIGN KEY (empleado_id) REFERENCES usuarios(id),
  CONSTRAINT ck_fac_total CHECK (total = subtotal - descuento_total),
  INDEX idx_fac_estado (estado)
) ENGINE=InnoDB;

CREATE TABLE pagos (
  id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  factura_id   INT UNSIGNED NOT NULL,
  comensal_id  INT UNSIGNED NULL,               
  metodo       ENUM('efectivo','tarjeta','transferencia') NOT NULL,
  monto        INT UNSIGNED NOT NULL,
  recibido     INT UNSIGNED NULL,              
  cambio       INT UNSIGNED NULL,
  caja_id      INT UNSIGNED NULL,
  pagado_en    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pag_fac  FOREIGN KEY (factura_id)  REFERENCES facturas(id),
  CONSTRAINT fk_pag_com  FOREIGN KEY (comensal_id) REFERENCES comensales(id),
  CONSTRAINT fk_pag_caja FOREIGN KEY (caja_id)     REFERENCES cajas(id),
  INDEX idx_pag_fac (factura_id, metodo)
) ENGINE=InnoDB;


CREATE TABLE pago_cambio_detalle (
  pago_id   INT UNSIGNED NOT NULL,
  valor     INT UNSIGNED NOT NULL,
  tipo      ENUM('billete','moneda') NOT NULL,
  cantidad  INT UNSIGNED NOT NULL,
  PRIMARY KEY (pago_id, valor, tipo),
  CONSTRAINT fk_pcd_pago FOREIGN KEY (pago_id) REFERENCES pagos(id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE division_cuenta (
  factura_id   INT UNSIGNED NOT NULL,
  comensal_id  INT UNSIGNED NOT NULL,
  bruto        INT UNSIGNED NOT NULL,
  descuento    INT UNSIGNED NOT NULL DEFAULT 0,
  a_pagar      INT UNSIGNED NOT NULL,
  PRIMARY KEY (factura_id, comensal_id),
  CONSTRAINT fk_dc_fac FOREIGN KEY (factura_id)  REFERENCES facturas(id),
  CONSTRAINT fk_dc_com FOREIGN KEY (comensal_id) REFERENCES comensales(id),
  CONSTRAINT ck_dc_neto CHECK (a_pagar = bruto - descuento)
) ENGINE=InnoDB;

CREATE TABLE anulaciones_factura (
  id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  factura_id   INT UNSIGNED NOT NULL,
  empleado_id  INT UNSIGNED NOT NULL,
  motivo       VARCHAR(200) NULL,
  anulada_en   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_an_fac FOREIGN KEY (factura_id)  REFERENCES facturas(id),
  CONSTRAINT fk_an_emp FOREIGN KEY (empleado_id) REFERENCES usuarios(id),
  INDEX idx_an_emp_hora (empleado_id, anulada_en)
) ENGINE=InnoDB;

CREATE TABLE alertas_fraude (
  id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  tipo         ENUM('anulaciones_frecuentes','anulacion_pagada_efectivo') NOT NULL,
  empleado_id  INT UNSIGNED NOT NULL,
  factura_id   INT UNSIGNED NULL,
  detalle      VARCHAR(255) NOT NULL,
  creada_en    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  revisada     BOOLEAN NOT NULL DEFAULT 0,
  CONSTRAINT fk_al_emp FOREIGN KEY (empleado_id) REFERENCES usuarios(id),
  CONSTRAINT fk_al_fac FOREIGN KEY (factura_id)  REFERENCES facturas(id)
) ENGINE=InnoDB;


CREATE TABLE movimientos_inventario (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  ingrediente_id  INT UNSIGNED NOT NULL,
  tipo            ENUM('entrada','consumo','ajuste','merma') NOT NULL,
  cantidad        DECIMAL(12,2) NOT NULL,      
  pedido_id       INT UNSIGNED NULL,
  nota            VARCHAR(150) NULL,
  creado_en       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_mi_ing FOREIGN KEY (ingrediente_id) REFERENCES ingredientes(id),
  CONSTRAINT fk_mi_ped FOREIGN KEY (pedido_id)      REFERENCES pedidos(id)
) ENGINE=InnoDB;

CREATE TABLE configuracion (
  clave        VARCHAR(50) PRIMARY KEY,
  valor        VARCHAR(100) NOT NULL,
  descripcion  VARCHAR(200) NULL
) ENGINE=InnoDB;

INSERT INTO roles (id, nombre, descripcion) VALUES
 (1,'admin','Administración total'),
 (2,'cajero','Toma pedidos, factura y cobra'),
 (3,'barista','Prepara pedidos'),
 (4,'cliente','Cliente del sitio web');

-- Contraseña de todos: Cafe1234!
INSERT INTO usuarios (id, rol_id, nombre, email, password_hash, telefono, fecha_nacimiento, es_empleado_vecino) VALUES
 (1,1,'Admin Cafetería','admin@cafeteria.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3000000001',NULL,0),
 (2,2,'Ana Gómez','ana@cafeteria.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3000000002','1995-03-14',0),
 (3,2,'Luis Pardo','luis@cafeteria.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3000000003','1998-07-22',0),
 (4,3,'Marta Ruiz','marta@cafeteria.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3000000004','1992-11-02',0),
 (5,4,'Laura Torres','laura@correo.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3100000005','1999-05-30',0),
 (6,4,'Carlos Mejía','carlos@correo.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3100000006','1990-09-18',0),
 (7,4,'Sofía Herrera','sofia@correo.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3100000007','2001-12-12',0),
 (8,4,'Andrés Cruz','andres@oficina.test','$2b$10$uhxaQnwQ1N6BR0LQOXweKeh/uEKDLHtei4KvPHzqUsKv1Rec6/QLe','3100000008','1988-01-25',1);

INSERT INTO productos (id, nombre, descripcion, tipo, es_cafe, aplica_combo, precio_base, costo, disponible) VALUES
 ( 1,'Espresso','Shot de café intenso','bebida',1,1, 5500,1800,1),
 ( 2,'Americano','Espresso largo con agua caliente','bebida',1,1, 6000,2000,1),
 ( 3,'Capuchino','Espresso con leche vaporizada y espuma','bebida',1,1, 8500,3000,1),
 ( 4,'Latte','Espresso con abundante leche','bebida',1,1, 9000,3200,1),
 ( 5,'Mocca','Espresso, chocolate y leche','bebida',1,1,10000,3800,1),
 ( 6,'Chocolate caliente','Chocolate espeso con leche','bebida',0,1, 8000,3000,1),
 ( 7,'Jarra de limonada','Jarra de 1 litro para compartir','bebida',0,0,18000,5000,1),
 ( 8,'Jugo de naranja','Naranja natural','bebida',0,1, 7500,3000,1),
 ( 9,'Brownie','Brownie de chocolate','postre',0,1, 7000,2500,1),
 (10,'Cheesecake','Porción de cheesecake de frutos rojos','postre',0,1, 9500,3500,1),
 (11,'Tiramisú','Porción de tiramisú','postre',0,1,10500,4000,1),
 (12,'Torta de chocolate','Porción de torta húmeda','postre',0,1, 8500,3000,1),
 (13,'Galleta chips de chocolate','Galleta artesanal','galleta',0,1, 4500,1500,1),
 (14,'Galleta de avena','Galleta artesanal con pasas','galleta',0,1, 4000,1300,1),
 (15,'Sándwich de jamón y queso','Pan artesanal tostado','comida',0,1,12000,5000,1);

INSERT INTO ingredientes (id, nombre, unidad, stock_actual, stock_minimo) VALUES
 (1,'Grano de café','g',900,500),
 (2,'Leche','ml',4000,2000),
 (3,'Jarabe de caramelo','ml',500,200),
 (4,'Jarabe de vainilla','ml',400,200),
 (5,'Chocolate en polvo','g',600,300),
 (6,'Limón','unidad',20,10),
 (7,'Naranja','unidad',30,10),
 (8,'Masa de galleta','unidad',25,10);

INSERT INTO recetas (producto_id, ingrediente_id, cantidad, opcional) VALUES
 (1,1,18,0),
 (2,1,18,0),
 (3,1,18,0),(3,2,150,0),(3,3,10,1),
 (4,1,18,0),(4,2,220,0),(4,4,10,1),
 (5,1,18,0),(5,2,180,0),(5,5,25,0),
 (6,2,250,0),(6,5,40,0),
 (7,6,6,0),
 (8,7,4,0),
 (13,8,1,0),
 (14,8,1,0);

INSERT INTO combos (id, nombre, precio, tipo_1, tipo_2) VALUES
 (1,'Combo bebida + postre',12000,'bebida','postre');

INSERT INTO festivos (fecha, nombre) VALUES
 ('2026-01-01','Año Nuevo'),
 ('2026-01-12','Reyes Magos'),
 ('2026-03-23','San José'),
 ('2026-04-02','Jueves Santo'),
 ('2026-04-03','Viernes Santo'),
 ('2026-05-01','Día del Trabajo'),
 ('2026-05-18','Ascensión del Señor'),
 ('2026-06-08','Corpus Christi'),
 ('2026-06-15','Sagrado Corazón'),
 ('2026-06-29','San Pedro y San Pablo'),
 ('2026-07-20','Independencia de Colombia'),
 ('2026-08-07','Batalla de Boyacá'),
 ('2026-08-17','Asunción de la Virgen'),
 ('2026-10-12','Día de la Raza'),
 ('2026-11-02','Todos los Santos'),
 ('2026-11-16','Independencia de Cartagena'),
 ('2026-12-08','Inmaculada Concepción'),
 ('2026-12-25','Navidad');

INSERT INTO calendario (fecha, dia_semana, abierto, es_festivo, dia_abierto_idx)
WITH RECURSIVE d (fecha) AS (
  SELECT DATE '2026-01-01'
  UNION ALL
  SELECT fecha + INTERVAL 1 DAY FROM d WHERE fecha < '2027-12-31'
)
SELECT fecha,
       WEEKDAY(fecha) + 1,
       IF(WEEKDAY(fecha) = 6, 0, 1),
       IF(EXISTS (SELECT 1 FROM festivos f WHERE f.fecha = d.fecha), 1, 0),
       SUM(IF(WEEKDAY(fecha) = 6, 0, 1)) OVER (ORDER BY fecha)
FROM d;

INSERT INTO reglas_precio (nombre, ajuste_pct, mes, dia_desde, dia_hasta, hora_desde, hora_hasta) VALUES
 ('Temporada de diciembre',      5.00, 12, NULL, NULL, NULL,       NULL),
 ('Mañanas entre semana',      -10.00, NULL, 1,   5,   '06:00:00', '12:00:00');

INSERT INTO descuentos (id, codigo, nombre, tipo, porcentaje, exclusivo, grupo_combinable, tope_grupo_pct, monto_minimo, dia_semana, hora_desde, hora_hasta) VALUES
 (1,'PROMO_GALLETA','Promo galleta: >$30.000 con al menos una galleta','promo_galleta',15,0,NULL,NULL,30000,NULL,NULL,NULL),
 (2,'FIDELIDAD','Cliente fiel: 4.º café a mitad de precio','fidelidad',50,0,NULL,NULL,NULL,NULL,NULL,NULL),
 (3,'CUMPLEANOS','Cupón de cumpleaños (no se mezcla)','cumpleanos',30,1,NULL,NULL,NULL,NULL,NULL,NULL),
 (4,'EMPLEADO','Empleado de la oficina vecina','empleado',10,0,'EMP_HH',25,NULL,NULL,NULL,NULL),
 (5,'HORA_FELIZ','Hora feliz','hora_feliz',15,0,'EMP_HH',25,NULL,NULL,'17:00:00','19:00:00'),
 (6,'MARTES_2X1','Martes: segunda bebida más barata a mitad de precio','segunda_bebida',50,0,NULL,NULL,NULL,2,NULL,NULL);

INSERT INTO cupones (usuario_id, descuento_id, codigo, valido_desde, valido_hasta) VALUES
 (7,3,'CUMPLE-SOFIA-2026','2026-12-01','2026-12-31');

INSERT INTO mesas (id, numero, capacidad, zona) VALUES
 (1,'M1',2,'Salón'),(2,'M2',2,'Salón'),(3,'M3',2,'Salón'),
 (4,'M4',4,'Salón'),(5,'M5',4,'Salón'),(6,'M6',4,'Salón'),
 (7,'M7',6,'Terraza'),(8,'M8',6,'Terraza');


INSERT INTO mesas_adyacentes (mesa_a, mesa_b) VALUES
 (1,2),(2,3),(3,4),(4,5),(5,6),(6,7),(7,8);

INSERT INTO reservas (id, usuario_id, nombre_contacto, telefono, personas, fecha_hora, estado, notas) VALUES
 (1,6,'Carlos Mejía','3100000006',7,'2026-12-04 20:00:00','confirmada','Cumpleaños de un amigo');
INSERT INTO reserva_mesas (reserva_id, mesa_id) VALUES (1,4),(1,5);

INSERT INTO cajas (id, nombre) VALUES (1,'Caja principal');
INSERT INTO caja_denominaciones (caja_id, valor, tipo, cantidad) VALUES
 (1,100000,'billete',2),(1,50000,'billete',3),(1,20000,'billete',6),
 (1,10000,'billete',5),(1,5000,'billete',4),(1,2000,'billete',3),
 (1,1000,'billete',0),
 (1,1000,'moneda',20),(1,500,'moneda',30),(1,200,'moneda',25),
 (1,100,'moneda',40),(1,50,'moneda',50);

INSERT INTO configuracion (clave, valor, descripcion) VALUES
 ('cola_peso_domicilio','10','Puntos de ventaja que tiene un domicilio al entrar a la cola'),
 ('cola_peso_minuto','1','Puntos que gana cualquier pedido por cada minuto esperando'),
 ('moneda','COP','Moneda; los montos son pesos enteros'),
 ('redondeo_precio','50','Los precios se redondean al múltiplo de 50 más cercano');

INSERT INTO movimientos_inventario (ingrediente_id, tipo, cantidad, nota, creado_en)
SELECT id, 'entrada', stock_actual, 'Inventario inicial', '2026-12-01 07:00:00' FROM ingredientes;

INSERT INTO carritos (id, usuario_id, estado) VALUES (1, 6, 'activo');
INSERT INTO carrito_items (carrito_id, producto_id, cantidad) VALUES (1,4,1),(1,9,1);

INSERT INTO pedidos (id, cliente_id, empleado_id, tipo, estado, direccion_entrega, telefono_contacto, creado_en, subtotal, descuento_total, total) VALUES

 ( 1,6,2,'mesa','entregado',NULL,NULL,'2026-11-23 15:20:00',25000,4000,21000),

 ( 2,5,2,'mesa','entregado',NULL,NULL,'2026-11-24 16:05:00',17000,4250,12750),

 ( 3,8,3,'domicilio','entregado','Cra 7 # 72-41, Bogotá','3100000008','2026-11-25 17:30:00',26500,6625,19875),
 ( 4,5,3,'mesa','entregado',NULL,NULL,'2026-11-26 09:10:00',5400,0,5400),
 ( 5,5,2,'mesa','entregado',NULL,NULL,'2026-11-27 15:40:00',13000,0,13000),
 ( 6,5,2,'mesa','entregado',NULL,NULL,'2026-11-28 16:10:00',19000,7000,12000),
 ( 7,5,3,'mesa','entregado',NULL,NULL,'2026-11-30 10:15:00',8100,4050,4050),
 ( 8,7,2,'mesa','entregado',NULL,NULL,'2026-11-28 12:30:00',39000,5850,33150),
 ( 9,NULL,3,'llevar','cancelado',NULL,NULL,'2026-12-02 13:50:00',5800,0,5800),
 (10,NULL,3,'llevar','cancelado',NULL,NULL,'2026-12-02 14:00:00',5800,0,5800),
 (11,NULL,3,'llevar','cancelado',NULL,NULL,'2026-12-02 14:10:00',5800,0,5800),
 (12,NULL,3,'llevar','cancelado',NULL,NULL,'2026-12-02 14:20:00',5800,0,5800),
 (13,6,2,'mesa','pendiente',NULL,NULL,'2026-12-03 10:05:00',8100,0,8100),
 (14,8,2,'domicilio','pendiente','Cra 7 # 72-41, Bogotá','3100000008','2026-12-03 10:20:00',8550,0,8550),
 (15,7,2,'domicilio','pendiente','Calle 85 # 15-20, Bogotá','3100000007','2026-12-03 10:25:00',5700,0,5700);

INSERT INTO pedido_items (id, pedido_id, producto_id, cantidad, precio_base, ajuste_pct, precio_unitario, costo_unitario) VALUES
 ( 1, 1, 4,2, 9000, 0.00, 9000,3200),
 ( 2, 1, 9,1, 7000, 0.00, 7000,2500),
 ( 3, 2, 3,2, 8500, 0.00, 8500,3000),
 ( 4, 3, 5,1,10000, 0.00,10000,3800),
 ( 5, 3,13,1, 4500, 0.00, 4500,1500),
 ( 6, 3,15,1,12000, 0.00,12000,5000),
 ( 7, 4, 2,1, 6000,-10.00, 5400,2000),
 ( 8, 5, 4,1, 9000, 0.00, 9000,3200),
 ( 9, 5,14,1, 4000, 0.00, 4000,1300),
 (10, 6, 3,1, 8500, 0.00, 8500,3000),
 (11, 6,11,1,10500, 0.00,10500,4000),
 (12, 7, 4,1, 9000,-10.00, 8100,3200),
 (13, 8,15,1,12000, 0.00,12000,5000),
 (14, 8,13,2, 4500, 0.00, 4500,1500),
 (15, 8, 7,1,18000, 0.00,18000,5000),
 (16, 9, 1,1, 5500, 5.00, 5800,1800),
 (17,10, 1,1, 5500, 5.00, 5800,1800),
 (18,11, 1,1, 5500, 5.00, 5800,1800),
 (19,12, 1,1, 5500, 5.00, 5800,1800),
 (20,13, 3,1, 8500,-5.00, 8100,3000),
 (21,14, 4,1, 9000,-5.00, 8550,3200),
 (22,15, 2,1, 6000,-5.00, 5700,2000);

INSERT INTO pedido_combos (pedido_id, combo_id, cantidad, precio_combo, ahorro) VALUES
 (1,1,1,12000,4000),   
 (6,1,1,12000,7000);   

INSERT INTO pedido_descuentos (pedido_id, descuento_id, concepto, porcentaje, monto) VALUES
 (2,6,'Martes: segunda bebida a mitad de precio',50.00,4250),
 (3,4,'Empleado oficina vecina',10.00,2650),
 (3,5,'Hora feliz',15.00,3975),
 (7,2,'Cliente fiel: 4.º café a mitad de precio',50.00,4050),
 (8,1,'Promo galleta',15.00,5850);

INSERT INTO asignacion_mesas (pedido_id, mesa_id, ocupada_desde) VALUES (13, 6, '2026-12-03 10:05:00');

INSERT INTO comensales (id, pedido_id, alias, usuario_id) VALUES
 (1,8,'Sofía',7),(2,8,'Camila',NULL),(3,8,'Julián',NULL);
INSERT INTO item_asignaciones (item_id, comensal_id, partes) VALUES
 (13,1,1),                 
 (14,2,1),(14,3,1),       
 (15,1,1),(15,2,1),(15,3,1); 
INSERT INTO facturas (id, pedido_id, numero, empleado_id, subtotal, descuento_total, total, estado, emitida_en) VALUES
 ( 1, 1,'FAC-0001',2,25000,4000,21000,'pagada','2026-11-23 15:50:00'),
 ( 2, 2,'FAC-0002',2,17000,4250,12750,'pagada','2026-11-24 16:30:00'),
 ( 3, 3,'FAC-0003',3,26500,6625,19875,'pagada','2026-11-25 17:55:00'),
 ( 4, 4,'FAC-0004',3, 5400,   0, 5400,'pagada','2026-11-26 09:30:00'),
 ( 5, 5,'FAC-0005',2,13000,   0,13000,'pagada','2026-11-27 16:00:00'),
 ( 6, 6,'FAC-0006',2,19000,7000,12000,'pagada','2026-11-28 16:40:00'),
 ( 7, 7,'FAC-0007',3, 8100,4050, 4050,'pagada','2026-11-30 10:40:00'),
 ( 8, 8,'FAC-0008',2,39000,5850,33150,'pagada','2026-11-28 13:15:00'),
 ( 9, 9,'FAC-0009',3, 5800,   0, 5800,'anulada','2026-12-02 13:55:00'),
 (10,10,'FAC-0010',3, 5800,   0, 5800,'anulada','2026-12-02 14:05:00'),
 (11,11,'FAC-0011',3, 5800,   0, 5800,'anulada','2026-12-02 14:15:00'),
 (12,12,'FAC-0012',3, 5800,   0, 5800,'anulada','2026-12-02 14:25:00');

INSERT INTO pagos (id, factura_id, comensal_id, metodo, monto, recibido, cambio, caja_id, pagado_en) VALUES
 ( 1, 1,NULL,'efectivo',     21000,21000,0,1,'2026-11-23 15:52:00'),
 ( 2, 2,NULL,'tarjeta',      12750,NULL,NULL,1,'2026-11-24 16:32:00'),
 ( 3, 3,NULL,'transferencia',19875,NULL,NULL,NULL,'2026-11-25 18:00:00'),
 ( 4, 4,NULL,'efectivo',      5400, 5400,0,1,'2026-11-26 09:32:00'),
 ( 5, 5,NULL,'tarjeta',      13000,NULL,NULL,1,'2026-11-27 16:02:00'),
 ( 6, 6,NULL,'tarjeta',      12000,NULL,NULL,1,'2026-11-28 16:42:00'),
 ( 7, 7,NULL,'efectivo',      4050, 4050,0,1,'2026-11-30 10:42:00'),
 ( 8, 8,   1,'tarjeta',      15300,NULL,NULL,1,'2026-11-28 13:20:00'),
 ( 9, 8,   2,'tarjeta',       8925,NULL,NULL,1,'2026-11-28 13:21:00'),
 (10, 8,   3,'tarjeta',       8925,NULL,NULL,1,'2026-11-28 13:22:00'),
 (11, 9,NULL,'efectivo',      5800,10000,4200,1,'2026-12-02 13:58:00');


INSERT INTO pago_cambio_detalle (pago_id, valor, tipo, cantidad) VALUES
 (11,2000,'billete',2),(11,200,'moneda',1);


INSERT INTO division_cuenta (factura_id, comensal_id, bruto, descuento, a_pagar) VALUES
 (8,1,18000,2700,15300),
 (8,2,10500,1575, 8925),
 (8,3,10500,1575, 8925);


INSERT INTO anulaciones_factura (factura_id, empleado_id, motivo, anulada_en) VALUES
 ( 9,3,'Error de digitación','2026-12-02 14:35:00'),
 (10,3,'Error de digitación','2026-12-02 14:40:00'),
 (11,3,'Cliente se fue',     '2026-12-02 14:45:00'),
 (12,3,'Cliente se fue',     '2026-12-02 14:50:00');
