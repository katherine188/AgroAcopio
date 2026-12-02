import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_database.dart';
import '../models/models.dart';
import 'config.dart';
import 'errors.dart';
import 'storage.dart';

final prefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError('prefs no inicializado'));
final storageProvider = Provider<Storage>((ref) => Storage(ref.watch(prefsProvider)));
/// Dirección del servidor PocketBase (editable en Ajustes, en la pantalla de inicio).
class ServerUrlNotifier extends Notifier<String> {
  @override
  String build() => ref.read(storageProvider).serverUrl ?? AppConfig.pbUrl;

  Future<void> guardar(String url) async {
    await ref.read(storageProvider).saveServerUrl(url);
    state = url;
  }

  Future<void> restablecer() async {
    await ref.read(storageProvider).clearServerUrl();
    state = AppConfig.pbUrl;
  }
}

final serverUrlProvider = NotifierProvider<ServerUrlNotifier, String>(ServerUrlNotifier.new);
final pbProvider = Provider<PocketBase>((ref) => PocketBase(ref.watch(serverUrlProvider)));

/// Base de datos local (Drift) con la caché para el modo sin conexión.
final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Pestaña activa de la navegación inferior (0 = Lotes, 1 = Anunciar, 2 = Mi cuenta, 3 = Precios).
final tabProvider = StateProvider<int>((_) => 0);

/// Productor con sesión iniciada (null = pantalla de login). Al abrir la app se restaura de la caché local.
class SessionNotifier extends Notifier<Productor?> {
  @override
  Productor? build() {
    final j = ref.read(storageProvider).productor;
    return j == null ? null : Productor.fromJson(j);
  }

  Future<void> login(String codigoIngresado) async {
    final codigo = codigoIngresado.trim().toUpperCase();
    if (codigo.isEmpty) throw const AppException('Ingrese su código de productor.');
    final pb = ref.read(pbProvider);
    final res = await pb.collection('productores').getList(
        perPage: 1, filter: pb.filter('codigo = {:c}', {'c': codigo}));
    if (res.items.isEmpty) throw const AppException('Código de productor no válido.');
    final p = Productor.fromRecord(res.items.first);
    await ref.read(storageProvider).saveSession(p.codigo, p.toJson());
    ref.read(tabProvider.notifier).state = 0;
    state = p;
  }

  Future<void> logout() async {
    await ref.read(dbProvider).limpiar();
    await ref.read(storageProvider).clear();
    state = null;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Productor?>(SessionNotifier.new);

/// true si el dispositivo tiene alguna conexión de red.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  bool on(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);
  yield on(await c.checkConnectivity());
  yield* c.onConnectivityChanged.map(on);
});
