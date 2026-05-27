# Sistema Administrativo para Gestión de Taxis (DB + API)

API REST en Node.js (Express) con base de datos SQLite, basada en el modelo relacional del documento `Proyecto_Final_ADMI.docx`.

## Requisitos

- Node.js 18+ (probado con Node 24)

## Uso rápido

1) Instalar dependencias:

```bash
npm install
```

2) (Opcional) reiniciar la base de datos:

```bash
npm run db:reset
```

3) Ejecutar la API:

```bash
npm run start
```

La API queda en `http://localhost:3000`.

## Sitio web

- Abre `http://localhost:3000/` para el panel admin (consume la API con JSON).

## Variables de entorno (producción)

- `PORT`: puerto de la API (default `3000`)
- `DB_PATH`: ruta del archivo SQLite (default `db/taxis.db` local; recomendado un volumen persistente en despliegue)

## Despliegue (Render, 1 servicio + disco persistente)

Incluye `render.yaml` para desplegar la API + sitio web (mismo servidor) y persistir `SQLite` en un disco.

Pasos:

1) Sube este proyecto a GitHub.
2) En Render: New → Blueprint → selecciona el repo.
3) Render crea el servicio `api-taxis` y el disco (montado en `/var/data`).
4) Abre la URL del servicio: `/` (web) y `/health` (API).

## Endpoints

- `GET /health`
- `GET /vencimientos` (vista unificada de vencimientos)

CRUD (GET lista, GET por id, POST, PUT, DELETE):

- `/empresas`
- `/propietarios`
- `/taxis`
- `/conductores`
- `/contratos`
- `/asignaciones`
- `/turnos`
- `/metodos-pago`
- `/recaudos`
- `/entidades`
- `/tipos-obligacion`
- `/obligaciones`
- `/polizas` (subtipo 1:1 de obligación)
- `/impuestos` (subtipo 1:1 de obligación)
- `/revisiones` (subtipo 1:1 de obligación)
- `/cuotas`
- `/pagos`
- `/tipos-documento`
- `/documentos-taxi`
- `/documentos-conductor`
- `/tipos-mantenimiento`
- `/mantenimientos`
- `/mantenimientos-detalle`
- `/categorias-gasto`
- `/gastos`
- `/incidencias`
- `/comparendos`
- `/alertas`

## Base de datos

- Archivo: `db/taxis.db`
- Esquema: `db/schema.sql`
