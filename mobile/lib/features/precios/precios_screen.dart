import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../shared/widgets.dart';

const _detalleCalidad = {'A': 'Paga el 100 % del precio', 'B': 'Paga el 70 % del precio', 'C': 'Paga el 40 % del precio'};

class PreciosScreen extends ConsumerWidget {
  const PreciosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider);
    return AsyncView<Loaded<List<Producto>>>(
      value: ref.watch(productosProvider),
      onRetry: () => ref.invalidate(productosProvider),
      builder: (res) => RefreshIndicator(
        onRefresh: () async => ref.invalidate(productosProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            SoftCard(
              child: Row(children: [
                const CircleAvatar(radius: 20, backgroundColor: AppColors.secondaryContainer, child: Icon(Icons.verified_outlined, color: AppColors.onSecondaryContainer)),
                const SizedBox(width: 12),
                const Expanded(child: Text('Precios del centro de acopio', style: TextStyle(fontWeight: FontWeight.w700))),
                Pill(online ? 'En vivo' : 'Caché local', bg: online ? AppColors.surfaceHigh : AppColors.peach, fg: online ? AppColors.onSurface : AppColors.amberText),
              ]),
            ),
            if (res.stale) ...[
              const SizedBox(height: 12),
              SoftCard(
                color: AppColors.peach,
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.history_toggle_off, color: AppColors.amberText),
                  SizedBox(width: 12),
                  Expanded(child: Text('Mostrando los últimos precios guardados en este teléfono. Pueden haber cambiado.', style: TextStyle(fontWeight: FontWeight.w600))),
                ]),
              ),
            ],
            const SizedBox(height: 20),
            const Text('Lista de precios vigentes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline, size: 16, color: AppColors.primary),
              SizedBox(width: 6),
              Expanded(child: Text('Precio por kilogramo según la calidad con la que se acepte tu lote.', style: TextStyle(color: AppColors.onSurfaceVariant))),
            ]),
            const SizedBox(height: 16),
            if (res.data.isEmpty)
              const SizedBox(height: 240, child: EmptyState(Icons.sell_outlined, 'Todavía no hay productos con precio.'))
            else
              for (final p in res.data)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SoftCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(color: AppColors.mintWash, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.eco_outlined, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p.nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                            Text('Vida útil: ${p.vidaUtil} días', style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      for (final e in factorCalidad.entries) _filaCalidad(e.key, p.precio * e.value, e.key == 'A'),
                    ]),
                  ),
                ),
            FilledButton(
              onPressed: () => ref.read(tabProvider.notifier).state = 1,
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_circle_outline, size: 20),
                SizedBox(width: 10),
                Text('Anunciar una entrega'),
              ]),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _filaCalidad(String q, double precio, bool destacada) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: destacada ? AppColors.surfaceLow : Colors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          CircleAvatar(radius: 14, backgroundColor: destacada ? AppColors.primary : AppColors.surfaceHigh,
              child: Text(q, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: destacada ? Colors.white : AppColors.onSurface))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Calidad $q', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(_detalleCalidad[q]!, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
            ]),
          ),
          Container(
            padding: destacada ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6) : EdgeInsets.zero,
            decoration: destacada ? BoxDecoration(color: AppColors.secondaryContainer, borderRadius: BorderRadius.circular(20)) : null,
            child: Text('${money(precio)} / kg', style: TextStyle(fontWeight: FontWeight.w800, fontSize: destacada ? 16 : 14, color: destacada ? AppColors.onSecondaryContainer : AppColors.onSurface)),
          ),
        ]),
      );
}
