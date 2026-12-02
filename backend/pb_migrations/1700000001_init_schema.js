/// <reference path="../pb_data/types.d.ts" />
// Esquema de AgroAcopio. Las reglas de negocio viven en pb_hooks/.
// Reglas de API "" = acceso público (el sistema no tiene autenticación),
// null = nadie desde la API (solo superusuario).
migrate((app) => {
  const mk = (def) => { const c = new Collection(def); app.save(c); return c; };
  const lecturaPublica = { listRule: "", viewRule: "" };

  const productos = mk({
    type: "base", name: "productos", ...lecturaPublica,
    createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, max: 100 },
      { type: "number", name: "precio_vigente_kg", required: true, min: 0.01 },
      { type: "number", name: "vida_util_dias", required: true, min: 1, onlyInt: true },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_productos_nombre ON productos (nombre)"],
  });

  const productores = mk({
    type: "base", name: "productores", ...lecturaPublica,
    createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, max: 120 },
      { type: "text", name: "telefono", required: true, pattern: "^[0-9]{8}$" },
      { type: "text", name: "codigo", required: true },
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productores_telefono ON productores (telefono)",
      "CREATE UNIQUE INDEX idx_productores_codigo ON productores (codigo)",
    ],
  });

  const puntos = mk({
    type: "base", name: "puntos_venta", ...lecturaPublica,
    createRule: "", updateRule: "", deleteRule: "",
    fields: [
      { type: "text", name: "nombre", required: true, max: 120 },
      { type: "text", name: "descripcion", max: 300 },
    ],
  });

  const lotes = mk({
    type: "base", name: "lotes", ...lecturaPublica,
    createRule: "", updateRule: "", deleteRule: null,
    fields: [
      { type: "relation", name: "producto", required: true, collectionId: productos.id, maxSelect: 1, cascadeDelete: false },
      { type: "relation", name: "productor", required: true, collectionId: productores.id, maxSelect: 1, cascadeDelete: false },
      { type: "text", name: "codigo", required: true },
      { type: "select", name: "estado", required: true, maxSelect: 1,
        values: ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"] },
      { type: "number", name: "cantidad_estimada_kg", required: true, min: 0.01 },
      { type: "date", name: "fecha_prevista_llegada", required: true },
      { type: "date", name: "fecha_recepcion" },
      { type: "number", name: "peso_bruto_kg", min: 0 },
      { type: "number", name: "peso_recipiente_kg", min: 0 },
      { type: "select", name: "calidad", maxSelect: 1, values: ["A", "B", "C"] },
      { type: "number", name: "precio_kg_congelado", min: 0 },
      { type: "text", name: "motivo_rechazo", max: 500 },
      { type: "file", name: "fotos", maxSelect: 3, maxSize: 5242880,
        mimeTypes: ["image/jpeg", "image/png", "image/webp"] },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_lotes_codigo ON lotes (codigo)"],
  });

  mk({
    type: "base", name: "despachos", ...lecturaPublica,
    createRule: "", updateRule: null, deleteRule: null,
    fields: [
      { type: "relation", name: "lote", required: true, collectionId: lotes.id, maxSelect: 1, cascadeDelete: false },
      { type: "relation", name: "punto_venta", required: true, collectionId: puntos.id, maxSelect: 1, cascadeDelete: false },
      { type: "number", name: "cantidad_kg", required: true, min: 0.001 },
      { type: "date", name: "fecha", required: true },
    ],
  });

  mk({
    type: "base", name: "pagos", ...lecturaPublica,
    createRule: "", updateRule: null, deleteRule: null,
    fields: [
      { type: "relation", name: "productor", required: true, collectionId: productores.id, maxSelect: 1, cascadeDelete: false },
      { type: "number", name: "monto", required: true, min: 0.01 },
      { type: "date", name: "fecha", required: true },
      { type: "text", name: "nota", max: 300 },
    ],
  });

  mk({
    type: "base", name: "eventos", ...lecturaPublica,
    createRule: null, updateRule: null, deleteRule: null,
    fields: [
      { type: "relation", name: "lote", required: true, collectionId: lotes.id, maxSelect: 1, cascadeDelete: false },
      { type: "text", name: "estado_anterior" },
      { type: "text", name: "estado_nuevo", required: true },
      { type: "date", name: "fecha", required: true },
      { type: "text", name: "actor" },
    ],
  });
}, (app) => {
  ["eventos", "pagos", "despachos", "lotes", "puntos_venta", "productores", "productos"].forEach((n) => {
    try { app.delete(app.findCollectionByNameOrId(n)); } catch (_) {}
  });
});
