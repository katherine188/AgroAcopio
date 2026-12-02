import 'package:drift/drift.dart';

import '../models/models.dart';
import 'app_database.dart';

/// Guarda y lee en Drift la última copia de los datos del servidor (reemplazo completo por tabla).
class Cache {
  Cache(this.db);
  final AppDatabase db;

  Future<void> guardarProductos(List<Producto> xs) => db.transaction(() async {
        await db.delete(db.cacheProductos).go();
        await db.batch((b) => b.insertAll(db.cacheProductos, [
              for (final x in xs) ProductoRow(id: x.id, nombre: x.nombre, precio: x.precio, vidaUtil: x.vidaUtil),
            ]));
      });

  Future<List<Producto>> leerProductos() async {
    final rows = await (db.select(db.cacheProductos)..orderBy([(t) => OrderingTerm.asc(t.nombre)])).get();
    return [for (final r in rows) Producto(id: r.id, nombre: r.nombre, precio: r.precio, vidaUtil: r.vidaUtil)];
  }

  Future<void> guardarLotes(List<Lote> xs) => db.transaction(() async {
        await db.delete(db.cacheLotes).go();
        await db.batch((b) => b.insertAll(db.cacheLotes, [
              for (final x in xs)
                LoteRow(
                  id: x.id, codigo: x.codigo, estado: x.estado, productoId: x.productoId,
                  cantidadEstimada: x.cantidadEstimada, fechaPrevista: x.fechaPrevista,
                  pesoBruto: x.pesoBruto, pesoRecipiente: x.pesoRecipiente, calidad: x.calidad,
                  precioKg: x.precioKg, motivo: x.motivo,
                ),
            ]));
      });

  Future<List<Lote>> leerLotes() async {
    final rows = await db.select(db.cacheLotes).get();
    return [
      for (final r in rows)
        Lote(
          id: r.id, codigo: r.codigo, estado: r.estado, productoId: r.productoId,
          cantidadEstimada: r.cantidadEstimada, fechaPrevista: r.fechaPrevista,
          pesoBruto: r.pesoBruto, pesoRecipiente: r.pesoRecipiente, calidad: r.calidad,
          precioKg: r.precioKg, motivo: r.motivo,
        ),
    ];
  }

  Future<void> guardarEventos(List<Evento> xs) => db.transaction(() async {
        await db.delete(db.cacheEventos).go();
        await db.batch((b) => b.insertAll(db.cacheEventos, [
              for (final x in xs) EventoRow(id: x.id, loteId: x.loteId, anterior: x.anterior, nuevo: x.nuevo, fecha: x.fecha),
            ]));
      });

  Future<List<Evento>> leerEventos() async {
    final rows = await (db.select(db.cacheEventos)..orderBy([(t) => OrderingTerm.asc(t.fecha)])).get();
    return [for (final r in rows) Evento(id: r.id, loteId: r.loteId, anterior: r.anterior, nuevo: r.nuevo, fecha: r.fecha)];
  }

  Future<void> guardarPagos(List<Pago> xs) => db.transaction(() async {
        await db.delete(db.cachePagos).go();
        await db.batch((b) => b.insertAll(db.cachePagos, [
              for (final x in xs) PagoRow(id: x.id, monto: x.monto, fecha: x.fecha, nota: x.nota),
            ]));
      });

  Future<List<Pago>> leerPagos() async {
    final rows = await (db.select(db.cachePagos)..orderBy([(t) => OrderingTerm.desc(t.fecha)])).get();
    return [for (final r in rows) Pago(id: r.id, monto: r.monto, fecha: r.fecha, nota: r.nota)];
  }
}
