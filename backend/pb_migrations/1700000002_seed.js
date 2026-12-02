/// <reference path="../pb_data/types.d.ts" />
// Datos de prueba. Se ejecutan UNA vez al primer arranque y todas las fechas se calculan
// a partir del momento actual (no hay fechas fijas). Escribe con app.save, por lo que no pasa
// por los hooks de petición: los eventos se crean aquí a mano, coherentes con cada etapa.
migrate((app) => {
  const T = new Date();
  const ymd = (d) => d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
  const dia = (n) => ymd(new Date(T.getFullYear(), T.getMonth(), T.getDate() + n));
  const fechaDia = (n) => dia(n) + " 00:00:00.000Z";
  const hace = (horas) => new Date(Date.now() - horas * 3600 * 1000).toISOString().replace("T", " ");
  const guardar = (col, data) => {
    const r = new Record(app.findCollectionByNameOrId(col));
    Object.keys(data).forEach((k) => r.set(k, data[k]));
    app.save(r);
    return r;
  };

  // Productos: vidas útiles 3, 5, 10 y 30 días
  const prod = {};
  [["Tomate", 45, 3], ["Mango", 60, 5], ["Yuca", 30, 10], ["Calabaza", 20, 30]].forEach((p) => {
    prod[p[0]] = guardar("productos", { nombre: p[0], precio_vigente_kg: p[1], vida_util_dias: p[2] });
  });

  // Productores (Fabio no tiene lotes)
  const ps = {};
  [["Ana", "Ana Pérez", "52000001", "PR-ANA001"], ["Bruno", "Bruno Díaz", "52000002", "PR-BRU002"],
   ["Carla", "Carla Gómez", "52000003", "PR-CAR003"], ["Diego", "Diego Ruiz", "52000004", "PR-DIE004"],
   ["Elena", "Elena Mora", "52000005", "PR-ELE005"], ["Fabio", "Fabio Cruz", "52000006", "PR-FAB006"],
  ].forEach((p) => { ps[p[0]] = guardar("productores", { nombre: p[1], telefono: p[2], codigo: p[3] }); });

  // Puntos de venta
  const pv = {};
  [["Mercado Central", "Mercado municipal, puestos 1 a 20"], ["Agromercado Norte", "Mercado agropecuario del norte"],
   ["Bodega Escolar", "Abastecimiento de comedores escolares"],
  ].forEach((p) => { pv[p[0]] = guardar("puntos_venta", { nombre: p[0], descripcion: p[1] }); });

  // Lotes. ev = [estado, horas atrás] en orden cronológico.
  const lotes = [
    { n: 1, pr: "Tomate", pd: "Ana", est: "aceptado", cant: 100, prev: -2, rec: -2, b: 108, c: 8, cal: "A",
      ev: [["anunciado", 100], ["recibido", 48], ["en_control", 47], ["aceptado", 46]] },
    { n: 2, pr: "Tomate", pd: "Bruno", est: "aceptado", cant: 80, prev: -1, rec: -1, b: 85, c: 5, cal: "B",
      ev: [["anunciado", 70], ["recibido", 24], ["en_control", 23], ["aceptado", 22]] },
    { n: 3, pr: "Mango", pd: "Carla", est: "aceptado", cant: 50, prev: -8, rec: -8, b: 54, c: 4, cal: "C", // vencido
      ev: [["anunciado", 220], ["recibido", 192], ["en_control", 191], ["aceptado", 190]] },
    { n: 4, pr: "Mango", pd: "Diego", est: "aceptado", cant: 120, prev: -1, rec: -1, b: 128, c: 8, cal: "A",
      ev: [["anunciado", 60], ["recibido", 24], ["en_control", 23], ["aceptado", 22]] },
    { n: 5, pr: "Yuca", pd: "Ana", est: "aceptado", cant: 200, prev: -3, rec: -3, b: 210, c: 10, cal: "B",
      ev: [["anunciado", 100], ["recibido", 72], ["en_control", 71], ["aceptado", 70]] },
    { n: 6, pr: "Calabaza", pd: "Bruno", est: "aceptado", cant: 300, prev: -5, rec: -5, b: 315, c: 15, cal: "A",
      ev: [["anunciado", 150], ["recibido", 120], ["en_control", 119], ["aceptado", 118]] },
    { n: 7, pr: "Tomate", pd: "Diego", est: "en_control", cant: 60, prev: 0, rec: 0, b: 60, c: 5,
      ev: [["anunciado", 30], ["recibido", 3], ["en_control", 2]] },
    { n: 8, pr: "Yuca", pd: "Elena", est: "recibido", cant: 90, prev: 0, rec: 0, b: 90, c: 10,
      ev: [["anunciado", 28], ["recibido", 1]] },
    { n: 9, pr: "Mango", pd: "Ana", est: "anunciado", cant: 150, prev: 2, ev: [["anunciado", 5]] },
    { n: 10, pr: "Calabaza", pd: "Carla", est: "anunciado", cant: 220, prev: 1, ev: [["anunciado", 3]] },
    { n: 11, pr: "Tomate", pd: "Elena", est: "rechazado", cant: 70, prev: -2, rec: -2, b: 70, c: 6,
      motivo: "Fruta con exceso de golpes y presencia de hongos",
      ev: [["anunciado", 90], ["recibido", 48], ["en_control", 47], ["rechazado", 46]] },
    { n: 12, pr: "Yuca", pd: "Bruno", est: "cancelado", cant: 100, prev: 3, ev: [["anunciado", 20], ["cancelado", 2]] },
  ];
  const lote = {};
  lotes.forEach((l) => {
    const aceptado = l.est === "aceptado";
    lote[l.n] = guardar("lotes", {
      producto: prod[l.pr].id, productor: ps[l.pd].id, codigo: "LT-A" + String(l.n).padStart(5, "0"),
      estado: l.est, cantidad_estimada_kg: l.cant, fecha_prevista_llegada: fechaDia(l.prev),
      fecha_recepcion: l.rec === undefined ? "" : fechaDia(l.rec),
      peso_bruto_kg: l.b || 0, peso_recipiente_kg: l.c || 0,
      calidad: l.cal || "", precio_kg_congelado: aceptado ? prod[l.pr].getFloat("precio_vigente_kg") : 0,
      motivo_rechazo: l.motivo || "",
    });
    let anterior = "";
    l.ev.forEach((e) => {
      guardar("eventos", { lote: lote[l.n].id, estado_anterior: anterior, estado_nuevo: e[0], fecha: hace(e[1]) });
      anterior = e[0];
    });
  });

  // Despachos (parciales, a más de un punto de venta)
  guardar("despachos", { lote: lote[1].id, punto_venta: pv["Mercado Central"].id, cantidad_kg: 40, fecha: hace(30) });
  guardar("despachos", { lote: lote[4].id, punto_venta: pv["Agromercado Norte"].id, cantidad_kg: 30, fecha: hace(10) });
  guardar("despachos", { lote: lote[5].id, punto_venta: pv["Bodega Escolar"].id, cantidad_kg: 50, fecha: hace(40) });

  // Pagos: Ana queda en saldo cero (4500 + 4200 acreditados); Bruno con saldo pendiente
  guardar("pagos", { productor: ps["Ana"].id, monto: 5000, fecha: hace(36), nota: "Primer pago" });
  guardar("pagos", { productor: ps["Ana"].id, monto: 3700, fecha: hace(12), nota: "Liquidación" });
  guardar("pagos", { productor: ps["Bruno"].id, monto: 3000, fecha: hace(20), nota: "Pago parcial" });
}, (app) => {
  ["eventos", "pagos", "despachos", "lotes", "puntos_venta", "productores", "productos"].forEach((n) => {
    try { app.truncateCollection(app.findCollectionByNameOrId(n)); } catch (_) {}
  });
});
