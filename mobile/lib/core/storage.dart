import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistencia ligera: código del productor (sesión) y marcas de qué datos ya están en la caché Drift.
class Storage {
  Storage(this._p);
  final SharedPreferences _p;

  Map<String, dynamic>? get productor {
    final s = _p.getString('productor');
    return s == null ? null : jsonDecode(s) as Map<String, dynamic>;
  }

  Future<void> saveSession(String codigo, Map<String, dynamic> productor) async {
    await _p.setString('codigo', codigo);
    await _p.setString('productor', jsonEncode(productor));
  }

  /// Dirección del servidor elegida en Ajustes (null = la de por defecto).
  String? get serverUrl => _p.getString('server_url');
  Future<void> saveServerUrl(String url) => _p.setString('server_url', url);
  Future<void> clearServerUrl() => _p.remove('server_url');

  /// Cierra sesión: borra sesión y marcas de caché, pero conserva la dirección del servidor.
  Future<void> clear() async {
    final url = serverUrl;
    await _p.clear();
    if (url != null) await saveServerUrl(url);
  }

  bool tieneCache(String key) => _p.getBool('cache_$key') ?? false;
  Future<void> marcarCache(String key) => _p.setBool('cache_$key', true);
}
