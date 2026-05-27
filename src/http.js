function ok(res, data) {
  res.json({ ok: true, data });
}

function fail(res, status, message, details) {
  res.status(status).json({ ok: false, error: { message, details } });
}

function asyncHandler(fn) {
  return (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);
}

module.exports = { ok, fail, asyncHandler };

