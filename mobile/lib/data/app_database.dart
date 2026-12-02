import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// Caché local para el modo sin conexión: copia del último dato recibido del servidor.

@DataClassName('ProductoRow')
class CacheProductos extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  RealColumn get precio => real()();
  IntColumn get vidaUtil => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoteRow')
class CacheLotes extends Table {
  TextColumn get id => text()();
  TextColumn get codigo => text()();
  TextColumn get estado => text()();
  TextColumn get productoId => text()();
  RealColumn get cantidadEstimada => real()();
  TextColumn get fechaPrevista => text()();
  RealColumn get pesoBruto => real()();
  RealColumn get pesoRecipiente => real()();
  TextColumn get calidad => text()();
  RealColumn get precioKg => real()();
  TextColumn get motivo => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EventoRow')
class CacheEventos extends Table {
  TextColumn get id => text()();
  TextColumn get loteId => text()();
  TextColumn get anterior => text()();
  TextColumn get nuevo => text()();
  TextColumn get fecha => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PagoRow')
class CachePagos extends Table {
  TextColumn get id => text()();
  RealColumn get monto => real()();
  TextColumn get fecha => text()();
  TextColumn get nota => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CacheProductos, CacheLotes, CacheEventos, CachePagos])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_abrir());

  @override
  int get schemaVersion => 1;

  /// Borra toda la caché (al cerrar sesión).
  Future<void> limpiar() => transaction(() async {
        for (final t in allTables) {
          await delete(t).go();
        }
      });
}

LazyDatabase _abrir() => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(dir.path, 'agroacopio.sqlite')));
    });
