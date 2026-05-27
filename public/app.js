const resources = [
  { label: "Empresas", path: "/empresas" },
  { label: "Propietarios", path: "/propietarios" },
  { label: "Taxis", path: "/taxis" },
  { label: "Conductores", path: "/conductores" },
  { label: "Contratos", path: "/contratos" },
  { label: "Asignaciones", path: "/asignaciones" },
  { label: "Turnos", path: "/turnos" },
  { label: "Métodos de pago", path: "/metodos-pago" },
  { label: "Recaudos", path: "/recaudos" },
  { label: "Entidades cobradoras", path: "/entidades" },
  { label: "Tipos de obligación", path: "/tipos-obligacion" },
  { label: "Obligaciones", path: "/obligaciones" },
  { label: "Pólizas (1:1)", path: "/polizas" },
  { label: "Impuestos (1:1)", path: "/impuestos" },
  { label: "Revisiones (1:1)", path: "/revisiones" },
  { label: "Cuotas", path: "/cuotas" },
  { label: "Pagos", path: "/pagos" },
  { label: "Tipos de documento", path: "/tipos-documento" },
  { label: "Documentos taxi", path: "/documentos-taxi" },
  { label: "Documentos conductor", path: "/documentos-conductor" },
  { label: "Tipos mantenimiento", path: "/tipos-mantenimiento" },
  { label: "Mantenimientos", path: "/mantenimientos" },
  { label: "Detalle mantenimiento", path: "/mantenimientos-detalle" },
  { label: "Categorías gasto", path: "/categorias-gasto" },
  { label: "Gastos", path: "/gastos" },
  { label: "Incidencias", path: "/incidencias" },
  { label: "Comparendos", path: "/comparendos" },
  { label: "Alertas", path: "/alertas" },
];

const els = {
  resource: document.getElementById("resource"),
  id: document.getElementById("id"),
  json: document.getElementById("json"),
  out: document.getElementById("out"),
  status: document.getElementById("status"),
  btnList: document.getElementById("btnList"),
  btnGet: document.getElementById("btnGet"),
  btnPost: document.getElementById("btnPost"),
  btnPut: document.getElementById("btnPut"),
  btnDel: document.getElementById("btnDel"),
  btnVenc: document.getElementById("btnVenc"),
};

function setStatus(kind, text) {
  els.status.className = "status" + (kind ? ` ${kind}` : "");
  els.status.textContent = text || "";
}

function pretty(value) {
  try {
    return JSON.stringify(value, null, 2);
  } catch {
    return String(value);
  }
}

function getBasePath() {
  return els.resource.value;
}

function getId() {
  const v = String(els.id.value || "").trim();
  return v ? v : null;
}

function getJsonBody() {
  const raw = String(els.json.value || "").trim();
  if (!raw) return {};
  return JSON.parse(raw);
}

async function request(method, path, body) {
  const init = { method, headers: {} };
  if (body !== undefined) {
    init.headers["content-type"] = "application/json";
    init.body = JSON.stringify(body);
  }

  const res = await fetch(path, init);
  const json = await res.json().catch(() => null);
  if (!res.ok) {
    const msg = json?.error?.message || `HTTP ${res.status}`;
    const details = json?.error?.details;
    throw new Error(details ? `${msg} (${pretty(details)})` : msg);
  }
  return json;
}

function fillResources() {
  for (const r of resources) {
    const opt = document.createElement("option");
    opt.value = r.path;
    opt.textContent = `${r.label} (${r.path})`;
    els.resource.appendChild(opt);
  }
  els.resource.value = "/taxis";
}

async function run(action) {
  setStatus("", "Cargando...");
  els.out.textContent = "{}";

  try {
    const base = getBasePath();
    const id = getId();
    const body = (action === "post" || action === "put") ? getJsonBody() : undefined;

    let path = base;
    let method = "GET";

    if (action === "list") method = "GET";
    if (action === "get") {
      if (!id) throw new Error("Falta ID");
      method = "GET";
      path = `${base}/${encodeURIComponent(id)}`;
    }
    if (action === "post") method = "POST";
    if (action === "put") {
      if (!id) throw new Error("Falta ID");
      method = "PUT";
      path = `${base}/${encodeURIComponent(id)}`;
    }
    if (action === "del") {
      if (!id) throw new Error("Falta ID");
      method = "DELETE";
      path = `${base}/${encodeURIComponent(id)}`;
    }
    if (action === "venc") {
      method = "GET";
      path = "/vencimientos";
    }

    const data = await request(method, path, body);
    els.out.textContent = pretty(data);
    setStatus("ok", `${method} ${path} OK`);
  } catch (err) {
    els.out.textContent = pretty({ ok: false, error: String(err?.message || err) });
    setStatus("err", String(err?.message || err));
  }
}

fillResources();

els.btnList.addEventListener("click", () => run("list"));
els.btnGet.addEventListener("click", () => run("get"));
els.btnPost.addEventListener("click", () => run("post"));
els.btnPut.addEventListener("click", () => run("put"));
els.btnDel.addEventListener("click", () => run("del"));
els.btnVenc.addEventListener("click", () => run("venc"));

