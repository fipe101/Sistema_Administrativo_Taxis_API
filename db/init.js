const fs = require("node:fs");
const path = require("node:path");

const Database = require("better-sqlite3");

function ensureDb({ dbPath, schemaPath }) {
  fs.mkdirSync(path.dirname(dbPath), { recursive: true });

  const db = new Database(dbPath);
  db.pragma("foreign_keys = ON");

  const schemaSql = fs.readFileSync(schemaPath, "utf8");
  db.exec(schemaSql);

  return db;
}

function resolveDbPath() {
  const raw = process.env.DB_PATH;
  if (raw && String(raw).trim() !== "") return String(raw).trim();
  return path.join(__dirname, "taxis.db");
}

module.exports = { ensureDb, resolveDbPath };
