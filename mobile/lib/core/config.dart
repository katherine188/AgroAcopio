class AppConfig {
  /// Dirección del servidor PocketBase. 10.0.2.2 es el PC anfitrión visto desde el emulador Android.
  /// Para un teléfono real: --dart-define=PB_URL=http://IP_DEL_PC:8090
  static const pbUrl = String.fromEnvironment('PB_URL', defaultValue: 'http://10.0.2.2:8090');
}
