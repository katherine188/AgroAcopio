import 'package:pocketbase/pocketbase.dart';

class AppException implements Exception {
  const AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Convierte cualquier error en un mensaje legible en español.
String errorText(Object e) {
  if (e is AppException) return e.message;
  if (e is ClientException) {
    if (e.statusCode == 0) return 'No se pudo conectar con el servidor.';
    final data = e.response['data'];
    if (data is Map && data.isNotEmpty) {
      final msgs = data.values.map((v) => v is Map ? v['message'] : null).whereType<String>();
      if (msgs.isNotEmpty) return msgs.join(' ');
    }
    final m = e.response['message'];
    if (m is String && m.isNotEmpty) return m;
  }
  return 'Ocurrió un error inesperado.';
}
