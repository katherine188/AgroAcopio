// Utilidades compartidas por los hooks. Se cargan con require(`${__hooks}/lib.js`).
const ALFABETO = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const FACTOR = { A: 1, B: 0.7, C: 0.4 };

const pad = (n) => (n < 10 ? "0" : "") + n;
const bad = (msg) => new BadRequestError(msg);
const round2 = (x) => Math.round(x * 100) / 100;

// Fecha local (YYYY-MM-DD) de la máquina donde corre el servidor.
function todayYmd() {
  const d = new Date();
  return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
}
const nowStr = () => new Date().toISOString().replace("T", " ");
const ymdOf = (s) => String(s).substring(0, 10);
const dateStr = (ymd) => ymd + " 00:00:00.000Z";
function addDays(ymd, n) {
  const d = new Date(ymd + "T00:00:00Z");
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().substring(0, 10);
}

// Sección crítica entre peticiones concurrentes (cada petición corre en su propia VM,
// por eso el candado es un directorio del sistema de archivos: mkdir es atómico).
function withLock(fn) {
  if (typeof $os.mkdir !== "function") return fn();
  const dir = $app.dataDir() + "/.locks";
  const lock = dir + "/agro";
  $os.mkdirAll(dir, 0o755);
  let got = false;
  for (let i = 0; i < 400 && !got; i++) {
    try { $os.mkdir(lock, 0o755); got = true; }
    catch (_) {
      try { // candado huérfano (> 15 s): se rompe
        if (Date.now() - $os.stat(lock).modTime().unixMilli() > 15000) $os.removeAll(lock);
      } catch (_e) {}
      sleep(25);
    }
  }
  if (!got) throw new ApiError(503, "El servidor está ocupado, intente de nuevo.", {});
  try { return fn(); }
  finally { try { $os.remove(lock); } catch (_) {} }
}

function findOne(col, filter, params) {
  const r = $app.findRecordsByFilter(col, filter, "", 1, 0, params);
  return r.length ? r[0] : null;
}

function codigoUnico(col, prefijo) {
  for (let i = 0; i < 30; i++) {
    const c = prefijo + $security.randomStringWithAlphabet(6, ALFABETO);
    if (!findOne(col, "codigo = {:c}", { c: c })) return c;
  }
  throw bad("No se pudo generar un código único, intente de nuevo.");
}

const netoDe = (l) => round2(l.getFloat("peso_bruto_kg") - l.getFloat("peso_recipiente_kg"));
const vencimientoDe = (l, producto) =>
  addDays(ymdOf(l.getString("fecha_recepcion")), producto.getInt("vida_util_dias"));

function existenciaDe(l) {
  const ds = $app.findRecordsByFilter("despachos", "lote = {:l}", "", 0, 0, { l: l.id });
  let sum = 0;
  ds.forEach((d) => { sum += d.getFloat("cantidad_kg"); });
  return round2(netoDe(l) - sum);
}

function valorDe(l) {
  const f = FACTOR[l.getString("calidad")];
  return f ? round2(netoDe(l) * l.getFloat("precio_kg_congelado") * f) : 0;
}

function saldoDe(productorId) {
  const lotes = $app.findRecordsByFilter("lotes", "productor = {:p} && estado = 'aceptado'", "", 0, 0, { p: productorId });
  const pagos = $app.findRecordsByFilter("pagos", "productor = {:p}", "", 0, 0, { p: productorId });
  let total = 0;
  lotes.forEach((l) => { total += valorDe(l); });
  pagos.forEach((p) => { total -= p.getFloat("monto"); });
  return round2(total);
}

// Solo el servidor escribe eventos (con $app.save, no por la API).
function registrarEvento(loteId, anterior, nuevo) {
  const ev = new Record($app.findCollectionByNameOrId("eventos"));
  ev.set("lote", loteId);
  ev.set("estado_anterior", anterior);
  ev.set("estado_nuevo", nuevo);
  ev.set("fecha", nowStr());
  $app.save(ev);
}

function validarProductor(r) {
  const nombre = r.getString("nombre").trim();
  if (!nombre) throw bad("El nombre es obligatorio.");
  r.set("nombre", nombre);
  const tel = r.getString("telefono");
  if (!/^[0-9]{8}$/.test(tel)) throw bad("El teléfono debe tener exactamente 8 dígitos.");
  if (findOne("productores", "telefono = {:t} && id != {:i}", { t: tel, i: r.id }))
    throw bad("Ya existe un productor con ese teléfono.");
}

function validarProducto(r) {
  const nombre = r.getString("nombre").trim();
  if (!nombre) throw bad("El nombre es obligatorio.");
  r.set("nombre", nombre);
  if (!(r.getFloat("precio_vigente_kg") > 0)) throw bad("El precio por kilo debe ser mayor que cero.");
  const v = r.getFloat("vida_util_dias");
  if (!(v >= 1) || Math.floor(v) !== v) throw bad("La vida útil debe ser un número entero de días (mínimo 1).");
}

// ¿El campo cambió respecto al valor guardado?
const cambio = (rec, campo) => rec.getString(campo) !== rec.original().getString(campo);

module.exports = {
  FACTOR, bad, round2, todayYmd, nowStr, ymdOf, dateStr, addDays, withLock, findOne,
  codigoUnico, netoDe, vencimientoDe, existenciaDe, valorDe, saldoDe, registrarEvento, cambio,
  validarProductor, validarProducto,
};
