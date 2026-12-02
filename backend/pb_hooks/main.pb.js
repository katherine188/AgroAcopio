/// <reference path="../pb_data/types.d.ts" />
// Reglas del servidor de AgroAcopio. Todas se aplican a cualquier petición a la API.
// IMPORTANTE: los handlers de PocketBase corren aislados; NO ven funciones ni variables de este
// archivo. Todo lo compartido vive en lib.js y se carga dentro de cada handler con require().

// ───────────────────────── Productores ─────────────────────────
onRecordCreateRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  return L.withLock(() => {
    L.validarProductor(e.record);
    e.record.set("codigo", L.codigoUnico("productores", "PR-")); // el cliente no puede fijarlo
    return e.next();
  });
}, "productores");

onRecordUpdateRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  return L.withLock(() => {
    if (L.cambio(e.record, "codigo")) throw L.bad("El código del productor no se puede modificar.");
    L.validarProductor(e.record);
    return e.next();
  });
}, "productores");

onRecordDeleteRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  const id = e.record.id;
  if (L.findOne("lotes", "productor = {:i}", { i: id }) || L.findOne("pagos", "productor = {:i}", { i: id }))
    throw L.bad("No se puede borrar un productor con lotes o pagos registrados.");
  return e.next();
}, "productores");

// ───────────────────────── Productos ─────────────────────────
onRecordCreateRequest((e) => { require(`${__hooks}/lib.js`).validarProducto(e.record); return e.next(); }, "productos");
onRecordUpdateRequest((e) => { require(`${__hooks}/lib.js`).validarProducto(e.record); return e.next(); }, "productos");
onRecordDeleteRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  if (L.findOne("lotes", "producto = {:i}", { i: e.record.id }))
    throw L.bad("No se puede borrar un producto con lotes asociados.");
  return e.next();
}, "productos");

// ───────────────────────── Puntos de venta ─────────────────────────
onRecordDeleteRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  if (L.findOne("despachos", "punto_venta = {:i}", { i: e.record.id }))
    throw L.bad("No se puede borrar un punto de venta con despachos registrados.");
  return e.next();
}, "puntos_venta");

// ───────────────────────── Lotes: creación ─────────────────────────
onRecordCreateRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  return L.withLock(() => {
    const r = e.record;
    if (!(r.getFloat("cantidad_estimada_kg") > 0)) throw L.bad("La cantidad estimada debe ser mayor que cero.");
    const prevista = L.ymdOf(r.getString("fecha_prevista_llegada"));
    if (!prevista || prevista < L.todayYmd()) throw L.bad("La fecha prevista de llegada no puede ser anterior a hoy.");
    r.set("fecha_prevista_llegada", L.dateStr(prevista));
    // Un lote siempre nace anunciado y sin valores de pesaje/calidad.
    r.set("estado", "anunciado");
    r.set("codigo", L.codigoUnico("lotes", "LT-"));
    r.set("peso_bruto_kg", 0); r.set("peso_recipiente_kg", 0);
    r.set("precio_kg_congelado", 0); r.set("calidad", ""); r.set("motivo_rechazo", "");
    r.set("fecha_recepcion", "");
    e.next();
    L.registrarEvento(r.id, "", "anunciado");
  });
}, "lotes");

// ───────────────────────── Lotes: máquina de estados ─────────────────────────
onRecordUpdateRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  return L.withLock(() => {
    const r = e.record;
    ["codigo", "producto", "productor", "cantidad_estimada_kg", "fecha_prevista_llegada"].forEach((c) => {
      if (L.cambio(r, c)) throw L.bad("El campo '" + c + "' del lote no se puede modificar.");
    });
    const FIJOS = ["peso_bruto_kg", "peso_recipiente_kg", "fecha_recepcion", "calidad", "precio_kg_congelado", "motivo_rechazo"];
    const sinCambios = (campos) => {
      if (campos.some((c) => L.cambio(r, c))) throw L.bad("Los valores ya fijados del lote no se pueden modificar.");
    };
    const antes = r.original().getString("estado");
    const ahora = r.getString("estado");

    if (antes === ahora) { sinCambios(FIJOS); return e.next(); }

    const PERMITIDAS = { anunciado: ["recibido", "cancelado"], recibido: ["en_control"], en_control: ["aceptado", "rechazado"] };
    if (!PERMITIDAS[antes]) throw L.bad("El lote está " + antes + " y ya no puede cambiar de etapa.");
    if (PERMITIDAS[antes].indexOf(ahora) < 0) throw L.bad("Cambio de etapa no permitido: " + antes + " → " + ahora + ".");

    if (ahora === "recibido") {
      const bruto = r.getFloat("peso_bruto_kg"), reci = r.getFloat("peso_recipiente_kg");
      if (!(bruto > 0)) throw L.bad("El peso bruto debe ser mayor que cero.");
      if (reci < 0) throw L.bad("El peso del recipiente no puede ser negativo.");
      if (reci > bruto) throw L.bad("El peso del recipiente no puede ser mayor que el peso bruto.");
      if (!(bruto - reci > 0)) throw L.bad("El peso neto debe ser mayor que cero.");
      r.set("fecha_recepcion", L.dateStr(L.todayYmd()));
      r.set("calidad", ""); r.set("precio_kg_congelado", 0); r.set("motivo_rechazo", "");
    } else if (ahora === "en_control") {
      sinCambios(FIJOS);
    } else if (ahora === "aceptado") {
      sinCambios(["peso_bruto_kg", "peso_recipiente_kg", "fecha_recepcion", "motivo_rechazo"]);
      if (["A", "B", "C"].indexOf(r.getString("calidad")) < 0) throw L.bad("Debe indicar la calidad (A, B o C).");
      const prod = $app.findRecordById("productos", r.getString("producto"));
      r.set("precio_kg_congelado", prod.getFloat("precio_vigente_kg")); // se copia y queda fijo
    } else if (ahora === "rechazado") {
      sinCambios(["peso_bruto_kg", "peso_recipiente_kg", "fecha_recepcion", "calidad", "precio_kg_congelado"]);
      const motivo = r.getString("motivo_rechazo").trim();
      if (!motivo) throw L.bad("Debe indicar el motivo del rechazo.");
      r.set("motivo_rechazo", motivo);
    } else if (ahora === "cancelado") {
      sinCambios(FIJOS);
    }

    e.next();
    L.registrarEvento(r.id, antes, ahora);
  });
}, "lotes");

// ───────────────────────── Despachos ─────────────────────────
onRecordCreateRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  return L.withLock(() => {
    const r = e.record;
    const cant = L.round2(r.getFloat("cantidad_kg"));
    if (!(cant > 0)) throw L.bad("La cantidad a despachar debe ser mayor que cero.");
    const lote = L.findOne("lotes", "id = {:i}", { i: r.getString("lote") });
    if (!lote) throw L.bad("Lote no encontrado.");
    if (lote.getString("estado") !== "aceptado") throw L.bad("Solo se pueden despachar lotes aceptados.");

    const producto = $app.findRecordById("productos", lote.getString("producto"));
    const hoy = L.todayYmd();
    const venc = L.vencimientoDe(lote, producto);
    if (venc < hoy) throw L.bad("Este lote está vencido y no se puede despachar.");

    const exist = L.existenciaDe(lote);
    if (cant > exist + 0.0001) throw L.bad("No puede despachar más de lo que hay (existencia del lote: " + exist.toFixed(2) + " kg).");

    // Primero vence, primero sale. Los lotes ya vencidos no bloquean (no se pueden despachar).
    const otros = $app.findRecordsByFilter("lotes", "producto = {:p} && estado = 'aceptado' && id != {:i}", "", 0, 0,
      { p: producto.id, i: lote.id });
    for (let i = 0; i < otros.length; i++) {
      const o = otros[i];
      const vo = L.vencimientoDe(o, producto);
      if (vo < venc && vo >= hoy && L.existenciaDe(o) > 0.0001)
        throw L.bad("Este lote no es el que vence primero. Despache antes el lote " + o.getString("codigo") + ".");
    }
    r.set("cantidad_kg", cant);
    r.set("fecha", L.nowStr());
    return e.next();
  });
}, "despachos");

// ───────────────────────── Pagos ─────────────────────────
onRecordCreateRequest((e) => {
  const L = require(`${__hooks}/lib.js`);
  return L.withLock(() => {
    const r = e.record;
    const monto = L.round2(r.getFloat("monto"));
    if (!(monto > 0)) throw L.bad("El monto debe ser mayor que cero.");
    const productor = L.findOne("productores", "id = {:i}", { i: r.getString("productor") });
    if (!productor) throw L.bad("Productor no encontrado.");
    const saldo = L.saldoDe(productor.id);
    if (monto > saldo + 0.004) throw L.bad("El pago supera el saldo pendiente (" + saldo.toFixed(2) + ").");
    r.set("monto", monto);
    r.set("fecha", L.nowStr());
    return e.next();
  });
}, "pagos");

// ───────────────────────── Inmutabilidad de despachos, pagos y eventos; no borrado ─────────────────────────
onRecordUpdateRequest(() => { throw new ForbiddenError("Los despachos, pagos y eventos no se pueden modificar."); }, "despachos", "pagos", "eventos");
onRecordDeleteRequest(() => { throw new ForbiddenError("Los lotes, despachos, pagos y eventos no se pueden borrar."); }, "lotes", "despachos", "pagos", "eventos");
onRecordCreateRequest(() => { throw new ForbiddenError("Los eventos solo los escribe el servidor."); }, "eventos");
