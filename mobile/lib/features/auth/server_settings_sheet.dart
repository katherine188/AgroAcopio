import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/config.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';

/// Ajustes: dirección del servidor PocketBase.
class ServerSettingsSheet extends ConsumerStatefulWidget {
  const ServerSettingsSheet({super.key});
  @override
  ConsumerState<ServerSettingsSheet> createState() => _ServerSettingsSheetState();
}

class _ServerSettingsSheetState extends ConsumerState<ServerSettingsSheet> {
  late final TextEditingController _url = TextEditingController(text: ref.read(serverUrlProvider));
  String? _error;
  String? _resultado;
  bool _resultadoOk = false;
  bool _probando = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  String get _limpia => _url.text.trim().replaceAll(RegExp(r'/+$'), '');

  String? _validar() {
    if (_limpia.isEmpty) return 'Ingrese la dirección del servidor.';
    final u = Uri.tryParse(_limpia);
    if (u == null || !(u.scheme == 'http' || u.scheme == 'https') || u.host.isEmpty) {
      return 'Use el formato http://IP:8090';
    }
    return null;
  }

  Future<void> _probar() async {
    final e = _validar();
    setState(() { _error = e; _resultado = null; });
    if (e != null) return;
    setState(() => _probando = true);
    try {
      final res = await http.get(Uri.parse('$_limpia/api/health')).timeout(const Duration(seconds: 6));
      setState(() {
        _resultadoOk = res.statusCode == 200;
        _resultado = _resultadoOk ? 'Conexión exitosa con el servidor.' : 'El servidor respondió con error (${res.statusCode}).';
      });
    } catch (_) {
      setState(() { _resultadoOk = false; _resultado = 'No se pudo conectar. Revise la dirección y que el servidor esté encendido.'; });
    } finally {
      if (mounted) setState(() => _probando = false);
    }
  }

  Future<void> _guardar() async {
    final e = _validar();
    setState(() => _error = e);
    if (e != null) return;
    await ref.read(serverUrlProvider.notifier).guardar(_limpia);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _restablecer() async {
    await ref.read(serverUrlProvider.notifier).restablecer();
    setState(() { _url.text = AppConfig.pbUrl; _error = null; _resultado = null; });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionTitle(Icons.settings_outlined, 'Ajustes'),
          const SizedBox(height: 16),
          const Text('Dirección del servidor', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text(
            'Emulador Android: http://10.0.2.2:8090\nTeléfono real: http://IP-DE-LA-PC:8090 (misma red Wi-Fi)',
            style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'http://192.168.1.10:8090',
              errorText: _error,
              prefixIcon: const Icon(Icons.dns_outlined, color: AppColors.onSurfaceVariant),
            ),
          ),
          if (_resultado != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(children: [
                Icon(_resultadoOk ? Icons.check_circle : Icons.error_outline, size: 18, color: _resultadoOk ? AppColors.primary : AppColors.error),
                const SizedBox(width: 6),
                Expanded(child: Text(_resultado!, style: TextStyle(fontWeight: FontWeight.w600, color: _resultadoOk ? AppColors.primary : AppColors.error))),
              ]),
            ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: const StadiumBorder()),
                onPressed: _probando ? null : _probar,
                child: Text(_probando ? 'Probando…' : 'Probar conexión'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)), onPressed: _guardar, child: const Text('Guardar'))),
          ]),
          Align(
            alignment: Alignment.center,
            child: TextButton(onPressed: _restablecer, child: const Text('Restablecer valor por defecto')),
          ),
        ]),
      ),
    );
  }
}
