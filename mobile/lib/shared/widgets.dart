import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../models/models.dart';

/// Tarjeta blanca con sombra cálida suave (nivel 1 del sistema de diseño).
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = Colors.white, this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Color(0x0D1E293B), blurRadius: 16, offset: Offset(0, 4), spreadRadius: -2),
            BoxShadow(color: Color(0x081E293B), blurRadius: 4, offset: Offset(0, 2), spreadRadius: -1),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

/// Panel interior tintado (filas de datos dentro de una tarjeta).
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.color = AppColors.surfaceLow, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: child,
      );
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.bg = AppColors.mintWash, this.fg = AppColors.primary, this.icon});
  final String text;
  final Color bg, fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
        ]),
      );
}

class _EstadoStyle {
  const _EstadoStyle(this.bg, this.fg, this.icon);
  final Color bg, fg;
  final IconData icon;
}

const _estilos = {
  'anunciado': _EstadoStyle(AppColors.secondaryContainer, AppColors.onSecondaryContainer, Icons.campaign_outlined),
  'recibido': _EstadoStyle(AppColors.surfaceHigh, Color(0xFF263143), Icons.move_to_inbox_outlined),
  'en_control': _EstadoStyle(AppColors.amberBg, Color(0xFFB45309), Icons.fact_check_outlined),
  'aceptado': _EstadoStyle(AppColors.primary, Colors.white, Icons.done_all),
  'rechazado': _EstadoStyle(AppColors.redBg, AppColors.redText, Icons.cancel_outlined),
  'cancelado': _EstadoStyle(Color(0xFFE2E8F0), Color(0xFF475569), Icons.block),
};

class EstadoBadge extends StatelessWidget {
  const EstadoBadge(this.estado, {super.key, this.texto});
  final String estado;
  final String? texto;

  @override
  Widget build(BuildContext context) {
    final s = _estilos[estado] ?? _estilos['cancelado']!;
    return Pill(texto ?? nombreEstado[estado] ?? estado, bg: s.bg, fg: s.fg, icon: s.icon);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.icon, this.text, {super.key, this.trailing});
  final IconData icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        if (trailing != null) trailing!,
      ]);
}

/// Aviso fijo de modo sin conexión (parte superior de la pantalla).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: AppColors.peach,
        padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 4, 16, 6),
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.cloud_off, size: 16, color: Color(0xFF2A1700)),
          SizedBox(width: 6),
          Flexible(
            child: Text('SIN CONEXIÓN · SOLO LECTURA · LOS DATOS PUEDEN ESTAR DESACTUALIZADOS',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: Color(0xFF2A1700))),
          ),
        ]),
      );
}

/// Encabezado de la app: aviso offline, título con punto de estado, código del productor y salida.
class AgroHeader extends ConsumerWidget {
  const AgroHeader({super.key, required this.title, this.subtitle, this.onBack, this.onLogout, required this.online, this.iniciales});
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final VoidCallback? onLogout;
  final bool online;
  final String? iniciales;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 1))]),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (!online) const OfflineBanner(),
        SafeArea(
          top: online,
          bottom: false,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                if (onBack != null)
                  IconButton(tooltip: 'Volver', onPressed: onBack, icon: const Icon(Icons.arrow_back))
                else
                  const CircleAvatar(radius: 20, backgroundColor: AppColors.secondaryContainer,
                      child: Icon(Icons.agriculture, color: AppColors.onSecondaryContainer, size: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                      if (onBack == null) ...[
                        const SizedBox(width: 6),
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: online ? AppColors.primary : Colors.orange, shape: BoxShape.circle)),
                      ],
                    ]),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant)),
                  ]),
                ),
                if (onLogout != null)
                  IconButton(tooltip: 'Cerrar sesión / cambiar código', onPressed: onLogout, icon: const Icon(Icons.logout, color: AppColors.onSurfaceVariant)),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary,
                  child: iniciales == null
                      ? const Icon(Icons.person, size: 18, color: Colors.white)
                      : Text(iniciales!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Carga, error (con reintento) o datos. Si ya hay datos, los mantiene mientras recarga.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.onRetry, required this.builder});
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(errorText(value.error!), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(160, 48)), onPressed: onRetry, child: const Text('Reintentar')),
          ]),
        ),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(color: AppColors.mintWash, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.onSurfaceVariant)),
          ]),
        ),
      );
}

String iniciales(String nombre) {
  final p = nombre.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
  if (p.isEmpty) return '?';
  return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
}
