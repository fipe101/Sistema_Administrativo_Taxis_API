PRAGMA foreign_keys = ON;

-- =========================
-- Flota y personas
-- =========================

CREATE TABLE IF NOT EXISTS empresa_administradora (
  id_empresa INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  nit TEXT,
  telefono TEXT,
  direccion TEXT,
  estado TEXT NOT NULL DEFAULT 'activo',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_empresa_nit ON empresa_administradora (nit) WHERE nit IS NOT NULL;

CREATE TABLE IF NOT EXISTS propietario (
  id_propietario INTEGER PRIMARY KEY AUTOINCREMENT,
  tipo TEXT NOT NULL,
  documento TEXT NOT NULL,
  nombre TEXT NOT NULL,
  telefono TEXT,
  correo TEXT,
  estado TEXT NOT NULL DEFAULT 'activo',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_propietario_documento ON propietario (documento);

CREATE TABLE IF NOT EXISTS taxi (
  id_taxi INTEGER PRIMARY KEY AUTOINCREMENT,
  id_empresa INTEGER NOT NULL,
  id_propietario INTEGER NOT NULL,
  placa TEXT NOT NULL,
  numero_movil TEXT NOT NULL,
  marca TEXT,
  modelo TEXT,
  anio INTEGER,
  color TEXT,
  estado TEXT NOT NULL DEFAULT 'disponible',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (id_empresa) REFERENCES empresa_administradora(id_empresa) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_propietario) REFERENCES propietario(id_propietario) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_taxi_placa ON taxi (placa);
CREATE UNIQUE INDEX IF NOT EXISTS uq_taxi_numero_movil ON taxi (numero_movil);

CREATE TABLE IF NOT EXISTS conductor (
  id_conductor INTEGER PRIMARY KEY AUTOINCREMENT,
  documento TEXT NOT NULL,
  nombres TEXT NOT NULL,
  apellidos TEXT NOT NULL,
  licencia TEXT NOT NULL,
  fecha_vencimiento_licencia TEXT,
  telefono TEXT,
  estado TEXT NOT NULL DEFAULT 'activo',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_conductor_documento ON conductor (documento);
CREATE UNIQUE INDEX IF NOT EXISTS uq_conductor_licencia ON conductor (licencia);

CREATE TABLE IF NOT EXISTS contrato_conductor (
  id_contrato INTEGER PRIMARY KEY AUTOINCREMENT,
  id_conductor INTEGER NOT NULL,
  tipo_contrato TEXT NOT NULL,
  fecha_inicio TEXT NOT NULL,
  fecha_fin TEXT,
  estado TEXT NOT NULL DEFAULT 'activo',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
  FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS asignacion_taxi (
  id_asignacion INTEGER PRIMARY KEY AUTOINCREMENT,
  id_taxi INTEGER NOT NULL,
  id_conductor INTEGER NOT NULL,
  fecha_inicio TEXT NOT NULL,
  fecha_fin TEXT,
  estado TEXT NOT NULL DEFAULT 'activa',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_asignacion_activa_por_taxi
  ON asignacion_taxi (id_taxi)
  WHERE estado = 'activa';

CREATE TABLE IF NOT EXISTS turno_operativo (
  id_turno INTEGER PRIMARY KEY AUTOINCREMENT,
  id_asignacion INTEGER NOT NULL,
  fecha_inicio TEXT NOT NULL,
  fecha_fin TEXT,
  km_inicial INTEGER NOT NULL,
  km_final INTEGER,
  estado TEXT NOT NULL DEFAULT 'abierto',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
  CHECK (km_final IS NULL OR km_final >= km_inicial),
  FOREIGN KEY (id_asignacion) REFERENCES asignacion_taxi(id_asignacion) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =========================
-- Catálogos y recaudos
-- =========================

CREATE TABLE IF NOT EXISTS metodo_pago (
  id_metodo_pago INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  estado TEXT NOT NULL DEFAULT 'activo'
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_metodo_pago_nombre ON metodo_pago (nombre);

CREATE TABLE IF NOT EXISTS recaudo_diario (
  id_recaudo INTEGER PRIMARY KEY AUTOINCREMENT,
  id_turno INTEGER NOT NULL,
  id_metodo_pago INTEGER NOT NULL,
  fecha TEXT NOT NULL,
  valor_bruto REAL NOT NULL,
  descuentos REAL NOT NULL DEFAULT 0,
  valor_entregado REAL NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (valor_bruto >= 0),
  CHECK (descuentos >= 0),
  CHECK (valor_entregado >= 0),
  FOREIGN KEY (id_turno) REFERENCES turno_operativo(id_turno) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_metodo_pago) REFERENCES metodo_pago(id_metodo_pago) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =========================
-- Obligaciones, cuotas y pagos
-- =========================

CREATE TABLE IF NOT EXISTS entidad_cobradora (
  id_entidad INTEGER PRIMARY KEY AUTOINCREMENT,
  tipo_entidad TEXT NOT NULL,
  nombre TEXT NOT NULL,
  nit TEXT,
  contacto TEXT,
  telefono TEXT,
  correo TEXT,
  estado TEXT NOT NULL DEFAULT 'activo'
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_entidad_nit ON entidad_cobradora (nit) WHERE nit IS NOT NULL;

CREATE TABLE IF NOT EXISTS tipo_obligacion (
  id_tipo_obligacion INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  periodicidad TEXT,
  estado TEXT NOT NULL DEFAULT 'activo'
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_tipo_obligacion_nombre ON tipo_obligacion (nombre);

CREATE TABLE IF NOT EXISTS obligacion_taxi (
  id_obligacion INTEGER PRIMARY KEY AUTOINCREMENT,
  id_taxi INTEGER NOT NULL,
  id_tipo_obligacion INTEGER NOT NULL,
  id_entidad INTEGER,
  concepto TEXT,
  referencia TEXT,
  fecha_inicio_vigencia TEXT,
  fecha_fin_vigencia TEXT,
  fecha_vencimiento TEXT,
  valor_total REAL,
  estado TEXT NOT NULL DEFAULT 'pendiente',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (fecha_fin_vigencia IS NULL OR fecha_inicio_vigencia IS NULL OR fecha_fin_vigencia >= fecha_inicio_vigencia),
  CHECK (valor_total IS NULL OR valor_total >= 0),
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_tipo_obligacion) REFERENCES tipo_obligacion(id_tipo_obligacion) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_entidad) REFERENCES entidad_cobradora(id_entidad) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS poliza_seguro (
  id_obligacion INTEGER PRIMARY KEY,
  numero_poliza TEXT NOT NULL,
  cobertura TEXT,
  valor_asegurado REAL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (valor_asegurado IS NULL OR valor_asegurado >= 0),
  FOREIGN KEY (id_obligacion) REFERENCES obligacion_taxi(id_obligacion) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_poliza_numero ON poliza_seguro (numero_poliza);

CREATE TABLE IF NOT EXISTS impuesto_taxi (
  id_obligacion INTEGER PRIMARY KEY,
  vigencia_anio INTEGER NOT NULL,
  municipio TEXT,
  factura TEXT,
  base_gravable REAL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (base_gravable IS NULL OR base_gravable >= 0),
  FOREIGN KEY (id_obligacion) REFERENCES obligacion_taxi(id_obligacion) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS revision_legal (
  id_obligacion INTEGER PRIMARY KEY,
  centro_revision TEXT,
  certificado TEXT,
  resultado TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (id_obligacion) REFERENCES obligacion_taxi(id_obligacion) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS cuota_obligacion (
  id_cuota INTEGER PRIMARY KEY AUTOINCREMENT,
  id_obligacion INTEGER NOT NULL,
  numero_cuota INTEGER NOT NULL,
  fecha_limite_pago TEXT NOT NULL,
  valor_cuota REAL NOT NULL,
  estado TEXT NOT NULL DEFAULT 'pendiente',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (valor_cuota >= 0),
  FOREIGN KEY (id_obligacion) REFERENCES obligacion_taxi(id_obligacion) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_cuota_numero_por_obligacion ON cuota_obligacion (id_obligacion, numero_cuota);

CREATE TABLE IF NOT EXISTS pago_obligacion (
  id_pago_obligacion INTEGER PRIMARY KEY AUTOINCREMENT,
  id_cuota INTEGER NOT NULL,
  id_metodo_pago INTEGER,
  fecha_pago TEXT NOT NULL,
  valor_pagado REAL NOT NULL,
  referencia TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (valor_pagado > 0),
  FOREIGN KEY (id_cuota) REFERENCES cuota_obligacion(id_cuota) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_metodo_pago) REFERENCES metodo_pago(id_metodo_pago) ON UPDATE CASCADE ON DELETE SET NULL
);

-- =========================
-- Documentos
-- =========================

CREATE TABLE IF NOT EXISTS tipo_documento (
  id_tipo_documento INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  aplica_a TEXT NOT NULL,
  estado TEXT NOT NULL DEFAULT 'activo'
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_tipo_documento_nombre_aplica ON tipo_documento (nombre, aplica_a);

CREATE TABLE IF NOT EXISTS documento_taxi (
  id_documento_taxi INTEGER PRIMARY KEY AUTOINCREMENT,
  id_taxi INTEGER NOT NULL,
  id_tipo_documento INTEGER NOT NULL,
  id_obligacion INTEGER,
  numero TEXT,
  fecha_emision TEXT,
  fecha_vencimiento TEXT,
  archivo_url TEXT,
  estado TEXT NOT NULL DEFAULT 'vigente',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_tipo_documento) REFERENCES tipo_documento(id_tipo_documento) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_obligacion) REFERENCES obligacion_taxi(id_obligacion) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS documento_conductor (
  id_documento_conductor INTEGER PRIMARY KEY AUTOINCREMENT,
  id_conductor INTEGER NOT NULL,
  id_tipo_documento INTEGER NOT NULL,
  numero TEXT,
  fecha_emision TEXT,
  fecha_vencimiento TEXT,
  archivo_url TEXT,
  estado TEXT NOT NULL DEFAULT 'vigente',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_tipo_documento) REFERENCES tipo_documento(id_tipo_documento) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =========================
-- Mantenimiento
-- =========================

CREATE TABLE IF NOT EXISTS tipo_mantenimiento (
  id_tipo_mantenimiento INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_tipo_mantenimiento_nombre ON tipo_mantenimiento (nombre);

CREATE TABLE IF NOT EXISTS mantenimiento (
  id_mantenimiento INTEGER PRIMARY KEY AUTOINCREMENT,
  id_taxi INTEGER NOT NULL,
  id_tipo_mantenimiento INTEGER NOT NULL,
  id_entidad INTEGER,
  fecha_inicio TEXT NOT NULL,
  fecha_fin TEXT,
  km INTEGER,
  costo_total REAL,
  estado TEXT NOT NULL DEFAULT 'programado',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
  CHECK (costo_total IS NULL OR costo_total >= 0),
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_tipo_mantenimiento) REFERENCES tipo_mantenimiento(id_tipo_mantenimiento) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_entidad) REFERENCES entidad_cobradora(id_entidad) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS detalle_mantenimiento (
  id_detalle_mantenimiento INTEGER PRIMARY KEY AUTOINCREMENT,
  id_mantenimiento INTEGER NOT NULL,
  descripcion TEXT NOT NULL,
  cantidad REAL NOT NULL DEFAULT 1,
  valor_unitario REAL NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (cantidad > 0),
  CHECK (valor_unitario >= 0),
  FOREIGN KEY (id_mantenimiento) REFERENCES mantenimiento(id_mantenimiento) ON UPDATE CASCADE ON DELETE CASCADE
);

-- =========================
-- Gastos
-- =========================

CREATE TABLE IF NOT EXISTS categoria_gasto (
  id_categoria_gasto INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_categoria_gasto_nombre ON categoria_gasto (nombre);

CREATE TABLE IF NOT EXISTS gasto_operativo (
  id_gasto INTEGER PRIMARY KEY AUTOINCREMENT,
  id_categoria_gasto INTEGER NOT NULL,
  id_taxi INTEGER,
  id_turno INTEGER,
  id_entidad INTEGER,
  fecha TEXT NOT NULL,
  valor REAL NOT NULL,
  descripcion TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (valor >= 0),
  FOREIGN KEY (id_categoria_gasto) REFERENCES categoria_gasto(id_categoria_gasto) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_turno) REFERENCES turno_operativo(id_turno) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_entidad) REFERENCES entidad_cobradora(id_entidad) ON UPDATE CASCADE ON DELETE SET NULL
);

-- =========================
-- Comparendos e incidencias
-- =========================

CREATE TABLE IF NOT EXISTS incidencia_operativa (
  id_incidencia INTEGER PRIMARY KEY AUTOINCREMENT,
  id_taxi INTEGER,
  id_conductor INTEGER,
  fecha TEXT NOT NULL,
  tipo TEXT NOT NULL,
  gravedad TEXT,
  descripcion TEXT,
  estado TEXT NOT NULL DEFAULT 'abierta',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS comparendo (
  id_comparendo INTEGER PRIMARY KEY AUTOINCREMENT,
  id_taxi INTEGER,
  id_conductor INTEGER,
  numero TEXT NOT NULL,
  fecha TEXT NOT NULL,
  valor REAL NOT NULL,
  fecha_limite TEXT,
  estado TEXT NOT NULL DEFAULT 'pendiente',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (valor >= 0),
  FOREIGN KEY (id_taxi) REFERENCES taxi(id_taxi) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_comparendo_numero ON comparendo (numero);

-- =========================
-- Alertas
-- =========================

CREATE TABLE IF NOT EXISTS alerta_vencimiento (
  id_alerta INTEGER PRIMARY KEY AUTOINCREMENT,
  id_obligacion INTEGER,
  id_documento_taxi INTEGER,
  id_documento_conductor INTEGER,
  id_mantenimiento INTEGER,
  fecha TEXT NOT NULL,
  tipo TEXT NOT NULL,
  mensaje TEXT NOT NULL,
  estado TEXT NOT NULL DEFAULT 'pendiente',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (id_obligacion) REFERENCES obligacion_taxi(id_obligacion) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_documento_taxi) REFERENCES documento_taxi(id_documento_taxi) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_documento_conductor) REFERENCES documento_conductor(id_documento_conductor) ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (id_mantenimiento) REFERENCES mantenimiento(id_mantenimiento) ON UPDATE CASCADE ON DELETE SET NULL
);

-- =========================
-- Vistas útiles (reportes)
-- =========================

CREATE VIEW IF NOT EXISTS vista_vencimientos_taxi AS
SELECT
  t.id_taxi,
  t.placa,
  'obligacion' AS origen,
  o.id_obligacion AS id_origen,
  o.fecha_vencimiento AS fecha_vencimiento,
  o.estado AS estado,
  o.concepto AS descripcion
FROM taxi t
JOIN obligacion_taxi o ON o.id_taxi = t.id_taxi
WHERE o.fecha_vencimiento IS NOT NULL
UNION ALL
SELECT
  t.id_taxi,
  t.placa,
  'documento_taxi' AS origen,
  d.id_documento_taxi AS id_origen,
  d.fecha_vencimiento AS fecha_vencimiento,
  d.estado AS estado,
  td.nombre AS descripcion
FROM taxi t
JOIN documento_taxi d ON d.id_taxi = t.id_taxi
JOIN tipo_documento td ON td.id_tipo_documento = d.id_tipo_documento
WHERE d.fecha_vencimiento IS NOT NULL
UNION ALL
SELECT
  t.id_taxi,
  t.placa,
  'mantenimiento' AS origen,
  m.id_mantenimiento AS id_origen,
  m.fecha_fin AS fecha_vencimiento,
  m.estado AS estado,
  tm.nombre AS descripcion
FROM taxi t
JOIN mantenimiento m ON m.id_taxi = t.id_taxi
JOIN tipo_mantenimiento tm ON tm.id_tipo_mantenimiento = m.id_tipo_mantenimiento
WHERE m.fecha_fin IS NOT NULL;

