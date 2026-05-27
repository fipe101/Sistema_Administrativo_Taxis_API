const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const path = require("node:path");

const { db } = require("./db");
const { createCrudRouter } = require("./crud");
const { fail, ok } = require("./http");

const app = express();

app.use(cors());
app.use(express.json({ limit: "2mb" }));
app.use(morgan("dev"));

app.get("/health", (req, res) => ok(res, { status: "up" }));

app.get("/vencimientos", (req, res) => {
  const rows = db
    .prepare(
      `SELECT * FROM vista_vencimientos_taxi
       ORDER BY fecha_vencimiento ASC`
    )
    .all();
  ok(res, rows);
});

app.use(
  "/empresas",
  createCrudRouter({
    express,
    db,
    table: "empresa_administradora",
    idColumn: "id_empresa",
    allowedColumns: ["nombre", "nit", "telefono", "direccion", "estado"],
  })
);

app.use(
  "/propietarios",
  createCrudRouter({
    express,
    db,
    table: "propietario",
    idColumn: "id_propietario",
    allowedColumns: ["tipo", "documento", "nombre", "telefono", "correo", "estado"],
  })
);

app.use(
  "/taxis",
  createCrudRouter({
    express,
    db,
    table: "taxi",
    idColumn: "id_taxi",
    allowedColumns: [
      "id_empresa",
      "id_propietario",
      "placa",
      "numero_movil",
      "marca",
      "modelo",
      "anio",
      "color",
      "estado",
    ],
  })
);

app.use(
  "/conductores",
  createCrudRouter({
    express,
    db,
    table: "conductor",
    idColumn: "id_conductor",
    allowedColumns: [
      "documento",
      "nombres",
      "apellidos",
      "licencia",
      "fecha_vencimiento_licencia",
      "telefono",
      "estado",
    ],
  })
);

app.use(
  "/contratos",
  createCrudRouter({
    express,
    db,
    table: "contrato_conductor",
    idColumn: "id_contrato",
    allowedColumns: ["id_conductor", "tipo_contrato", "fecha_inicio", "fecha_fin", "estado"],
  })
);

app.use(
  "/asignaciones",
  createCrudRouter({
    express,
    db,
    table: "asignacion_taxi",
    idColumn: "id_asignacion",
    allowedColumns: ["id_taxi", "id_conductor", "fecha_inicio", "fecha_fin", "estado"],
  })
);

app.use(
  "/turnos",
  createCrudRouter({
    express,
    db,
    table: "turno_operativo",
    idColumn: "id_turno",
    allowedColumns: ["id_asignacion", "fecha_inicio", "fecha_fin", "km_inicial", "km_final", "estado"],
  })
);

app.use(
  "/metodos-pago",
  createCrudRouter({
    express,
    db,
    table: "metodo_pago",
    idColumn: "id_metodo_pago",
    allowedColumns: ["nombre", "descripcion", "estado"],
  })
);

app.use(
  "/recaudos",
  createCrudRouter({
    express,
    db,
    table: "recaudo_diario",
    idColumn: "id_recaudo",
    allowedColumns: ["id_turno", "id_metodo_pago", "fecha", "valor_bruto", "descuentos", "valor_entregado"],
  })
);

app.use(
  "/entidades",
  createCrudRouter({
    express,
    db,
    table: "entidad_cobradora",
    idColumn: "id_entidad",
    allowedColumns: ["tipo_entidad", "nombre", "nit", "contacto", "telefono", "correo", "estado"],
  })
);

app.use(
  "/tipos-obligacion",
  createCrudRouter({
    express,
    db,
    table: "tipo_obligacion",
    idColumn: "id_tipo_obligacion",
    allowedColumns: ["nombre", "periodicidad", "estado"],
  })
);

app.use(
  "/obligaciones",
  createCrudRouter({
    express,
    db,
    table: "obligacion_taxi",
    idColumn: "id_obligacion",
    allowedColumns: [
      "id_taxi",
      "id_tipo_obligacion",
      "id_entidad",
      "concepto",
      "referencia",
      "fecha_inicio_vigencia",
      "fecha_fin_vigencia",
      "fecha_vencimiento",
      "valor_total",
      "estado",
    ],
  })
);

app.use(
  "/polizas",
  createCrudRouter({
    express,
    db,
    table: "poliza_seguro",
    idColumn: "id_obligacion",
    allowedColumns: ["id_obligacion", "numero_poliza", "cobertura", "valor_asegurado"],
  })
);

app.use(
  "/impuestos",
  createCrudRouter({
    express,
    db,
    table: "impuesto_taxi",
    idColumn: "id_obligacion",
    allowedColumns: ["id_obligacion", "vigencia_anio", "municipio", "factura", "base_gravable"],
  })
);

app.use(
  "/revisiones",
  createCrudRouter({
    express,
    db,
    table: "revision_legal",
    idColumn: "id_obligacion",
    allowedColumns: ["id_obligacion", "centro_revision", "certificado", "resultado"],
  })
);

app.use(
  "/cuotas",
  createCrudRouter({
    express,
    db,
    table: "cuota_obligacion",
    idColumn: "id_cuota",
    allowedColumns: ["id_obligacion", "numero_cuota", "fecha_limite_pago", "valor_cuota", "estado"],
  })
);

app.use(
  "/pagos",
  createCrudRouter({
    express,
    db,
    table: "pago_obligacion",
    idColumn: "id_pago_obligacion",
    allowedColumns: ["id_cuota", "id_metodo_pago", "fecha_pago", "valor_pagado", "referencia"],
  })
);

app.use(
  "/tipos-documento",
  createCrudRouter({
    express,
    db,
    table: "tipo_documento",
    idColumn: "id_tipo_documento",
    allowedColumns: ["nombre", "aplica_a", "estado"],
  })
);

app.use(
  "/documentos-taxi",
  createCrudRouter({
    express,
    db,
    table: "documento_taxi",
    idColumn: "id_documento_taxi",
    allowedColumns: [
      "id_taxi",
      "id_tipo_documento",
      "id_obligacion",
      "numero",
      "fecha_emision",
      "fecha_vencimiento",
      "archivo_url",
      "estado",
    ],
  })
);

app.use(
  "/documentos-conductor",
  createCrudRouter({
    express,
    db,
    table: "documento_conductor",
    idColumn: "id_documento_conductor",
    allowedColumns: ["id_conductor", "id_tipo_documento", "numero", "fecha_emision", "fecha_vencimiento", "archivo_url", "estado"],
  })
);

app.use(
  "/tipos-mantenimiento",
  createCrudRouter({
    express,
    db,
    table: "tipo_mantenimiento",
    idColumn: "id_tipo_mantenimiento",
    allowedColumns: ["nombre", "descripcion"],
  })
);

app.use(
  "/mantenimientos",
  createCrudRouter({
    express,
    db,
    table: "mantenimiento",
    idColumn: "id_mantenimiento",
    allowedColumns: ["id_taxi", "id_tipo_mantenimiento", "id_entidad", "fecha_inicio", "fecha_fin", "km", "costo_total", "estado"],
  })
);

app.use(
  "/mantenimientos-detalle",
  createCrudRouter({
    express,
    db,
    table: "detalle_mantenimiento",
    idColumn: "id_detalle_mantenimiento",
    allowedColumns: ["id_mantenimiento", "descripcion", "cantidad", "valor_unitario"],
  })
);

app.use(
  "/categorias-gasto",
  createCrudRouter({
    express,
    db,
    table: "categoria_gasto",
    idColumn: "id_categoria_gasto",
    allowedColumns: ["nombre", "descripcion"],
  })
);

app.use(
  "/gastos",
  createCrudRouter({
    express,
    db,
    table: "gasto_operativo",
    idColumn: "id_gasto",
    allowedColumns: ["id_categoria_gasto", "id_taxi", "id_turno", "id_entidad", "fecha", "valor", "descripcion"],
  })
);

app.use(
  "/incidencias",
  createCrudRouter({
    express,
    db,
    table: "incidencia_operativa",
    idColumn: "id_incidencia",
    allowedColumns: ["id_taxi", "id_conductor", "fecha", "tipo", "gravedad", "descripcion", "estado"],
  })
);

app.use(
  "/comparendos",
  createCrudRouter({
    express,
    db,
    table: "comparendo",
    idColumn: "id_comparendo",
    allowedColumns: ["id_taxi", "id_conductor", "numero", "fecha", "valor", "fecha_limite", "estado"],
  })
);

app.use(
  "/alertas",
  createCrudRouter({
    express,
    db,
    table: "alerta_vencimiento",
    idColumn: "id_alerta",
    allowedColumns: ["id_obligacion", "id_documento_taxi", "id_documento_conductor", "id_mantenimiento", "fecha", "tipo", "mensaje", "estado"],
  })
);

// Sitio web estático (admin simple)
app.use(express.static(path.join(__dirname, "..", "public")));

app.use((req, res) => fail(res, 404, "Ruta no existe"));

// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  const message = err && err.message ? err.message : "Error interno";
  fail(res, 500, message);
});

const port = Number(process.env.PORT || 3000);
app.listen(port, () => {
  // eslint-disable-next-line no-console
  console.log(`API escuchando en http://localhost:${port}`);
});
