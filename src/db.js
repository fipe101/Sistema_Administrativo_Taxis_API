const path = require("node:path");

const { ensureDb, resolveDbPath } = require("../db/init");

const schemaPath = path.join(__dirname, "..", "db", "schema.sql");
const dbPath = resolveDbPath();

const db = ensureDb({ dbPath, schemaPath });

module.exports = { db };
