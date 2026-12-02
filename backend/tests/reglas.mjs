// Pruebas de las reglas del servidor contra un PocketBase en marcha (Node 18+, sin dependencias).
//   node tests/reglas.mjs [http://127.0.0.1:8090]
// Crea sus propios datos de prueba (prefijo "TEST-") y usa los lotes de la semilla solo para
// intentos que el servidor debe RECHAZAR. Después de correrlo, borre pb_data/ y reinicie el
// servidor para volver a los datos de prueba limpios antes de hacer commit.
const BASE = process.argv[2] || 'http://127.0.0.1:8090';
const api = (p) => `${BASE}/api/collections/${p}`;
let ok = 0, fail = 0;

async function call(method, url, body) {
  const res = await fetch(url, { method, headers: { 'Content-Type': 'application/json' }, body: body ? JSON.stringify(body) : undefined });
  let data = null; try { data = await res.json(); } catch {}
  return { status: res.status, data, msg: data?.message || '' };
}
const post = (c, b) => call('POST', api(`${c}/records`), b);
const patch = (c, id, b) => call('PATCH', api(`${c}/records/${id}`), b);
const del = (c, id) => call('DELETE', api(`${c}/records/${id}`));
const list = async (c, filter) => (await call('GET', api(`${c}/records?perPage=200${filter ? '&filter=' + encodeURIComponent(filter) : ''}`))).data?.items ?? [];
const t = (name, cond, extra = '') => { cond ? ok++ : fail++; console.log(`${cond ? 'PASS' : 'FAIL'} ${name}${cond ? '' : '  -> ' + extra}`); };
const pad = (n) => String(n).padStart(2, '0');
const ymd = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
const hoy = ymd(new Date());
const ayer = ymd(new Date(Date.now() - 86400000));
const uid = Math.random().toString(36).slice(2, 7).toUpperCase();

const un = async (codigo) => (await list('lotes', `codigo = '${codigo}'`))[0];
const nuevoAceptado = async (producto, productor, kg, precio = null) => {
  let r = await post('lotes', { producto, productor, cantidad_estimada_kg: kg, fecha_prevista_llegada: hoy });
  const id = r.data.id;
  await patch('lotes', id, { estado: 'recibido', peso_bruto_kg: kg, peso_recipiente_kg: 0 });
  await patch('lotes', id, { estado: 'en_control' });
  r = await patch('lotes', id, { estado: 'aceptado', calidad: 'A' });
  return r.data;
};

try {
  // ── Datos propios de la prueba ──
  const prod = (await post('productos', { nombre: `TEST-Prod-${uid}`, precio_vigente_kg: 10, vida_util_dias: 5 })).data;
  const pv = (await post('puntos_venta', { nombre: `TEST-PV-${uid}` })).data;
  let r = await post('productores', { nombre: 'TEST Productor', telefono: String(60000000 + Math.floor(Math.random() * 9999999)), codigo: 'HACK' });
  const pr = r.data;
  t('productor: el servidor genera el código (ignora el enviado)', r.status === 200 && pr.codigo !== 'HACK' && pr.codigo.startsWith('PR-'), JSON.stringify(r.data));
  r = await post('productores', { nombre: 'Dup', telefono: pr.telefono }); t('productor: teléfono duplicado rechazado', r.status === 400, r.msg);
  r = await post('productores', { nombre: 'Corto', telefono: '123' }); t('productor: teléfono de 8 dígitos', r.status === 400, r.msg);
  r = await patch('productores', pr.id, { codigo: 'OTRO' }); t('productor: código inmutable', r.status === 400, r.msg);

  // ── Lotes y máquina de estados ──
  r = await post('lotes', { producto: prod.id, productor: pr.id, cantidad_estimada_kg: 10, fecha_prevista_llegada: ayer }); t('lote: fecha pasada rechazada', r.status === 400, r.msg);
  r = await post('lotes', { producto: prod.id, productor: pr.id, cantidad_estimada_kg: 0, fecha_prevista_llegada: hoy }); t('lote: cantidad > 0', r.status === 400, r.msg);
  r = await post('lotes', { producto: prod.id, productor: pr.id, cantidad_estimada_kg: 100, fecha_prevista_llegada: hoy, estado: 'aceptado', codigo: 'X', calidad: 'A', precio_kg_congelado: 999 });
  const L = r.data;
  t('lote: nace anunciado, con su propio código y sin valores', r.status === 200 && L.estado === 'anunciado' && L.codigo.startsWith('LT-') && !L.calidad && L.precio_kg_congelado === 0, JSON.stringify(r.data));
  r = await patch('lotes', L.id, { estado: 'aceptado', calidad: 'A' }); t('estados: no se puede saltar etapas', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'recibido', peso_bruto_kg: 50, peso_recipiente_kg: 60 }); t('recibir: recipiente > bruto rechazado', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'recibido', peso_bruto_kg: 110, peso_recipiente_kg: 10 }); t('recibir: ok', r.status === 200 && r.data.fecha_recepcion.startsWith(hoy), r.msg);
  r = await patch('lotes', L.id, { peso_bruto_kg: 500 }); t('congelado: el peso no cambia después de recibido', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'cancelado' }); t('estados: recibido → cancelado prohibido', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'en_control' }); t('recibido → en_control', r.status === 200, r.msg);
  r = await patch('lotes', L.id, { estado: 'rechazado', motivo_rechazo: '   ' }); t('rechazar sin motivo rechazado', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'aceptado' }); t('aceptar sin calidad rechazado', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'aceptado', calidad: 'B', precio_kg_congelado: 1 }); t('aceptar: el servidor fija el precio del producto', r.status === 200 && r.data.precio_kg_congelado === 10, r.msg);
  await patch('productos', prod.id, { precio_vigente_kg: 99 });
  t('el lote conserva su precio si cambia el del producto', (await un(L.codigo)).precio_kg_congelado === 10);
  await patch('productos', prod.id, { precio_vigente_kg: 10 }); // se restaura para los cálculos de saldo
  r = await patch('lotes', L.id, { calidad: 'A' }); t('congelado: la calidad no cambia', r.status === 400, r.msg);
  r = await patch('lotes', L.id, { estado: 'en_control' }); t('aceptado es estado final', r.status === 400, r.msg);
  const evs = (await list('eventos', `lote = '${L.id}'`)).sort((a, b) => a.fecha.localeCompare(b.fecha)).map((e) => e.estado_nuevo).join();
  t('historial: un evento por cambio', evs === 'anunciado,recibido,en_control,aceptado', evs);
  r = await post('eventos', { lote: L.id, estado_nuevo: 'x', fecha: '2020-01-01 00:00:00.000Z' }); t('eventos: crear por API prohibido', r.status === 403 || r.status === 400, `${r.status} ${r.msg}`);
  const ev = (await list('eventos', `lote = '${L.id}'`))[0];
  r = await patch('eventos', ev.id, { estado_nuevo: 'x' }); t('eventos: editar prohibido', r.status === 403 || r.status === 400 || r.status === 404, `${r.status}`);
  r = await del('eventos', ev.id); t('eventos: borrar prohibido', r.status !== 204, `${r.status}`);
  r = await del('lotes', L.id); t('lotes no se borran', r.status !== 204, `${r.status}`);

  // ── Existencias (neto 100 kg) ──
  r = await post('despachos', { lote: L.id, punto_venta: pv.id, cantidad_kg: 70 }); t('despacho parcial ok', r.status === 200, r.msg);
  r = await post('despachos', { lote: L.id, punto_venta: pv.id, cantidad_kg: 40 }); t('despacho: no más de lo que hay', r.status === 400, r.msg);
  const dId = (await list('despachos', `lote = '${L.id}'`))[0].id;
  r = await patch('despachos', dId, { cantidad_kg: 1 }); t('despachos no se editan', r.status !== 200, `${r.status}`);
  r = await del('despachos', dId); t('despachos no se borran', r.status !== 204, `${r.status}`);

  // ── Simultaneidad: dos despachos de 70 kg sobre un lote de 100 kg ──
  const L2 = await nuevoAceptado(prod.id, pr.id, 100);
  const dd = await Promise.all([1, 2].map(() => post('despachos', { lote: L2.id, punto_venta: pv.id, cantidad_kg: 70 })));
  t('simultáneos: solo un despacho cabe (uno 200, otro 400)', dd.filter((x) => x.status === 200).length === 1 && dd.filter((x) => x.status === 400).length === 1, dd.map((x) => x.status).join());

  // ── FIFO y vencidos con la semilla (solo intentos que deben fallar) ──
  const fifo = await un('LT-A00002'), primero = await un('LT-A00001'), vencido = await un('LT-A00003');
  if (fifo && primero && vencido) {
    r = await post('despachos', { lote: fifo.id, punto_venta: pv.id, cantidad_kg: 1 }); t('FIFO (semilla): LT-A00002 no sale antes que LT-A00001', r.status === 400 && /vence primero/.test(r.msg), r.msg);
    r = await post('despachos', { lote: vencido.id, punto_venta: pv.id, cantidad_kg: 1 }); t('vencido (semilla): LT-A00003 no se despacha', r.status === 400 && /vencido/.test(r.msg), r.msg);
  } else console.log('(se omiten las pruebas con la semilla: no se encontraron LT-A00001..3)');

  // ── Pagos ──  L (100kg, B, $10 -> 700) y L2 (100kg, A -> 1000) => saldo 1700
  r = await post('pagos', { productor: pr.id, monto: 5000 }); t('pago > saldo rechazado', r.status === 400 && /supera el saldo/.test(r.msg), r.msg);
  r = await post('pagos', { productor: pr.id, monto: 0 }); t('pago con monto 0 rechazado', r.status === 400, r.msg);
  const pp = await Promise.all([1, 2].map(() => post('pagos', { productor: pr.id, monto: 1000 })));
  t('simultáneos: solo un pago de 1000 cabe en 1700', pp.filter((x) => x.status === 200).length === 1 && pp.filter((x) => x.status === 400).length === 1, pp.map((x) => x.status).join());
  const pagoId = (await list('pagos', `productor = '${pr.id}'`))[0].id;
  r = await patch('pagos', pagoId, { monto: 1 }); t('pagos no se editan', r.status !== 200, `${r.status}`);
  r = await del('pagos', pagoId); t('pagos no se borran', r.status !== 204, `${r.status}`);

  // ── No borrado con registros asociados ──
  r = await del('productores', pr.id); t('no se borra un productor con lotes', r.status === 400, `${r.status} ${r.msg}`);
  r = await del('productos', prod.id); t('no se borra un producto con lotes', r.status === 400, `${r.status} ${r.msg}`);
  r = await del('puntos_venta', pv.id); t('no se borra un punto de venta con despachos', r.status === 400, `${r.status} ${r.msg}`);
} catch (e) {
  fail++; console.error('ERROR: no se pudo completar (¿el servidor está en marcha en', BASE + '?)', e.message);
}
console.log(`\n${ok} correctas, ${fail} fallidas`);
process.exit(fail ? 1 : 0);
