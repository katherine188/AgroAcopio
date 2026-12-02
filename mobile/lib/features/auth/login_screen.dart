import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';
import 'server_settings_sheet.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _codigo = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_codigo.text.trim().isEmpty) {
      setState(() => _error = 'Ingrese su código de productor.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(sessionProvider.notifier).login(_codigo.text);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = ref.watch(onlineProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          // Estado de conexión
          SoftCard(
            color: AppColors.surfaceHigh,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Icon(online ? Icons.sensors : Icons.cloud_off, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('Terminal de campo', style: TextStyle(fontWeight: FontWeight.w600))),
              Pill(online ? 'En línea' : 'Sin conexión',
                  bg: online ? AppColors.secondaryContainer : AppColors.peach,
                  fg: online ? AppColors.onSecondaryContainer : AppColors.amberText),
              IconButton(
                tooltip: 'Ajustes',
                icon: const Icon(Icons.settings_outlined, color: AppColors.primary),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  builder: (_) => const ServerSettingsSheet(),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          // Bienvenida
          SoftCard(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Pill('Acceso de productores', icon: Icons.eco_outlined, bg: AppColors.secondaryContainer, fg: AppColors.onSecondaryContainer),
              const SizedBox(height: 16),
              const Text('Bienvenido Productor', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Anuncia tus entregas, sigue tus lotes y consulta tu cuenta desde la parcela.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 15)),
              const SizedBox(height: 16),
              Stack(alignment: Alignment.center, children: [
                Container(width: 84, height: 84, decoration: const BoxDecoration(color: AppColors.surfaceContainer, shape: BoxShape.circle),
                    child: const Icon(Icons.agriculture, size: 44, color: AppColors.primary)),
                const Positioned(right: -4, bottom: 0, child: CircleAvatar(radius: 14, backgroundColor: AppColors.primary, child: Icon(Icons.verified, size: 16, color: Colors.white))),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          // Formulario
          SoftCard(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionTitle(Icons.badge_outlined, 'Ingresa tu código de productor',
                  trailing: Text('REQUERIDO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant))),
              const SizedBox(height: 6),
              const Text('Escribe el código que te entregó el centro de acopio.', style: TextStyle(color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 14),
              TextField(
                controller: _codigo,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 1),
                decoration: InputDecoration(
                  hintText: 'PR-XXXXXX',
                  errorText: _error,
                  prefixIcon: const Icon(Icons.qr_code_2, color: AppColors.onSurfaceVariant),
                  suffixIcon: IconButton(tooltip: 'Borrar', icon: const Icon(Icons.cancel_outlined), onPressed: () => setState(() { _codigo.clear(); _error = null; })),
                ),
                onSubmitted: (_) => online && !_busy ? _entrar() : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                onPressed: online && !_busy ? _entrar : null,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(_busy ? 'Validando…' : 'Validar e ingresar'),
                  const SizedBox(width: 12),
                  const CircleAvatar(radius: 14, backgroundColor: Color(0x33000000), child: Icon(Icons.arrow_forward, size: 16, color: Colors.white)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('Servidor: ${ref.watch(serverUrlProvider)}', style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
              ),
              if (!online)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('Se necesita conexión para ingresar por primera vez.', style: TextStyle(color: AppColors.amberText, fontWeight: FontWeight.w600)),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          SoftCard(
            color: AppColors.surfaceLow,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.smartphone, color: AppColors.primary)),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Dispositivo confiable', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  SizedBox(height: 4),
                  Text('Tu código se valida en el servidor y queda guardado en este teléfono para entrar directo la próxima vez.',
                      style: TextStyle(color: AppColors.onSurfaceVariant)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          SoftCard(
            child: Row(children: [
              const CircleAvatar(radius: 24, backgroundColor: AppColors.peach, child: Icon(Icons.support_agent, color: AppColors.amberText)),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('¿No recuerdas tu código?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('Consúltalo con el personal del centro de acopio.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
