const { fail, ok } = require("./http");

function parseId(value) {
  const id = Number(value);
  return Number.isInteger(id) && id > 0 ? id : null;
}

function createCrudRouter({ express, db, table, idColumn = "id", allowedColumns }) {
  const router = express.Router();

  const cols = allowedColumns?.length ? allowedColumns : null;
  const selectSql = `SELECT * FROM ${table}`;
  const selectByIdSql = `SELECT * FROM ${table} WHERE ${idColumn} = ?`;
  const deleteSql = `DELETE FROM ${table} WHERE ${idColumn} = ?`;

  router.get(
    "/",
    (req, res) => {
      const rows = db.prepare(selectSql).all();
      ok(res, rows);
    }
  );

  router.get(
    "/:id",
    (req, res) => {
      const id = parseId(req.params.id);
      if (!id) return fail(res, 400, "id inválido");
      const row = db.prepare(selectByIdSql).get(id);
      if (!row) return fail(res, 404, "No encontrado");
      ok(res, row);
    }
  );

  router.post(
    "/",
    (req, res) => {
      const payload = req.body && typeof req.body === "object" ? req.body : {};
      const keys = Object.keys(payload);
      if (keys.length === 0) return fail(res, 400, "Body vacío");

      const insertKeys = cols ? keys.filter((k) => cols.includes(k)) : keys;
      if (insertKeys.length === 0) return fail(res, 400, "No hay campos permitidos");

      const placeholders = insertKeys.map(() => "?").join(", ");
      const sql = `INSERT INTO ${table} (${insertKeys.join(", ")}) VALUES (${placeholders})`;
      const values = insertKeys.map((k) => payload[k]);
      const info = db.prepare(sql).run(values);

      const row = db.prepare(selectByIdSql).get(info.lastInsertRowid);
      ok(res, row);
    }
  );

  router.put(
    "/:id",
    (req, res) => {
      const id = parseId(req.params.id);
      if (!id) return fail(res, 400, "id inválido");

      const payload = req.body && typeof req.body === "object" ? req.body : {};
      const keys = Object.keys(payload);
      if (keys.length === 0) return fail(res, 400, "Body vacío");

      const updateKeys = cols ? keys.filter((k) => cols.includes(k)) : keys;
      if (updateKeys.length === 0) return fail(res, 400, "No hay campos permitidos");

      const setClause = updateKeys.map((k) => `${k} = ?`).join(", ");
      const sql = `UPDATE ${table} SET ${setClause}, updated_at = datetime('now') WHERE ${idColumn} = ?`;
      const values = updateKeys.map((k) => payload[k]);
      const info = db.prepare(sql).run([...values, id]);
      if (info.changes === 0) return fail(res, 404, "No encontrado");

      const row = db.prepare(selectByIdSql).get(id);
      ok(res, row);
    }
  );

  router.delete(
    "/:id",
    (req, res) => {
      const id = parseId(req.params.id);
      if (!id) return fail(res, 400, "id inválido");

      const info = db.prepare(deleteSql).run(id);
      if (info.changes === 0) return fail(res, 404, "No encontrado");
      ok(res, { deleted: true });
    }
  );

  return router;
}

module.exports = { createCrudRouter };

