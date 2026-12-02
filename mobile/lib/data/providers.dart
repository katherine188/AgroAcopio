import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import '../core/providers.dart';
import '../models/models.dart';
import 'cache.dart';

/// Resultado de una carga: `stale` = viene de la caché local (sin conexión), puede estar desactualizado.
class Loaded<T> {
  const Loaded(this.data, {this.stale = false});
  final T data;
  final bool stale;
}

final cacheProvider = Provider<Cache>((ref) => Cache(ref.watch(dbProvider)));

/// Pide los datos al servidor y los guarda en Drift; si no hay conexión, devuelve el último dato guardado.
Future<Loaded<List<T>>> fetchCached<T>(
  Ref ref,
  String key, {
  required Future<List<T>> Function() net,
  required Future<void> Function(List<T>) guardar,
  required Future<List<T>> Function() leer,
}) async {
  final st = ref.read(storageProvider);
  final List<T> data;
  try {
    data = await net();
  } catch (_) {
    if (!st.tieneCache(key)) rethrow;
    return Loaded(await leer(), stale: true);
  }
  try {
    await guardar(data);
    await st.marcarCache(key);
  } catch (_) {
    // Si falla guardar la copia local, igual se muestran los datos frescos.
  }
  return Loaded(data);
}

final productosProvider = FutureProvider<Loaded<List<Producto>>>((ref) {
  final pb = ref.watch(pbProvider);
  final cache = ref.watch(cacheProvider);
  return fetchCached<Producto>(
    ref, 'productos',
    net: () async => (await pb.collection('productos').getFullList(sort: 'nombre')).map(Producto.fromRecord).toList(),
    guardar: cache.guardarProductos,
    leer: cache.leerProductos,
  );
});

final lotesProvider = FutureProvider<Loaded<List<Lote>>>((ref) async {
  final p = ref.watch(sessionProvider);
  if (p == null) return const Loaded([]);
  final pb = ref.watch(pbProvider);
  final cache = ref.watch(cacheProvider);
  final r = await fetchCached<Lote>(
    ref, 'lotes',
    net: () async => (await pb.collection('lotes').getFullList(filter: pb.filter('productor = {:p}', {'p': p.id})))
        .map(Lote.fromRecord).toList(),
    guardar: cache.guardarLotes,
    leer: cache.leerLotes,
  );
  final orden = [...r.data]..sort((a, b) => b.fechaPrevista.compareTo(a.fechaPrevista));
  return Loaded(orden, stale: r.stale);
});

final eventosProvider = FutureProvider<Loaded<List<Evento>>>((ref) async {
  final p = ref.watch(sessionProvider);
  if (p == null) return const Loaded([]);
  final pb = ref.watch(pbProvider);
  final cache = ref.watch(cacheProvider);
  return fetchCached<Evento>(
    ref, 'eventos',
    net: () async => (await pb.collection('eventos').getFullList(
            filter: pb.filter('lote.productor = {:p}', {'p': p.id}), sort: 'fecha'))
        .map(Evento.fromRecord).toList(),
    guardar: cache.guardarEventos,
    leer: cache.leerEventos,
  );
});

final pagosProvider = FutureProvider<Loaded<List<Pago>>>((ref) async {
  final p = ref.watch(sessionProvider);
  if (p == null) return const Loaded([]);
  final pb = ref.watch(pbProvider);
  final cache = ref.watch(cacheProvider);
  return fetchCached<Pago>(
    ref, 'pagos',
    net: () async => (await pb.collection('pagos').getFullList(
            filter: pb.filter('productor = {:p}', {'p': p.id}), sort: '-fecha'))
        .map(Pago.fromRecord).toList(),
    guardar: cache.guardarPagos,
    leer: cache.leerPagos,
  );
});

/// true si algún dato mostrado viene de la caché (no se pudo contactar al servidor).
final staleProvider = Provider<bool>((ref) {
  bool s(AsyncValue<Loaded<dynamic>> v) => v.valueOrNull?.stale ?? false;
  return s(ref.watch(lotesProvider)) || s(ref.watch(pagosProvider)) || s(ref.watch(productosProvider));
});

/// Las acciones que requieren servidor solo están disponibles con conexión.
final onlineProvider = Provider<bool>((ref) {
  if (!(ref.watch(connectivityProvider).valueOrNull ?? true)) return false;
  return !ref.watch(staleProvider);
});

void refrescarTodo(WidgetRef ref) {
  ref.invalidate(productosProvider);
  ref.invalidate(lotesProvider);
  ref.invalidate(eventosProvider);
  ref.invalidate(pagosProvider);
}

/// Suscripciones realtime: los cambios de etapa, pagos y precios aparecen sin refrescar.
final realtimeProvider = Provider<void>((ref) {
  if (ref.watch(sessionProvider) == null) return;
  final pb = ref.watch(pbProvider);
  Future<UnsubscribeFunc> sub(String col, ProviderOrFamily p) =>
      pb.collection(col).subscribe('*', (_) => ref.invalidate(p)).then<UnsubscribeFunc>((u) => u, onError: (_) => () async {});
  final subs = [
    sub('lotes', lotesProvider),
    sub('eventos', eventosProvider),
    sub('pagos', pagosProvider),
    sub('productos', productosProvider),
  ];
  // Red de seguridad: si el canal realtime se cae (red, firewall), igual se refresca cada 15 s.
  final timer = Timer.periodic(const Duration(seconds: 15), (_) {
    ref.invalidate(lotesProvider);
    ref.invalidate(eventosProvider);
    ref.invalidate(pagosProvider);
    ref.invalidate(productosProvider);
  });
  ref.onDispose(() {
    timer.cancel();
    for (final s in subs) {
      s.then((u) => u()).catchError((_) {});
    }
  });
});
