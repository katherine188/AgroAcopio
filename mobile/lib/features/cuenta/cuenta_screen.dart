import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../shared/widgets.dart';

class CuentaScreen extends ConsumerWidget {
  const CuentaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<Loaded<List<Lote>>>(
      value: ref.watch(lotesProvider),
      onRetry: () => refrescarTodo(ref),
      builder: (lotes) => AsyncView<Loaded<List<Pago>>>(
        value: ref.watch(pagosProvider),
        onRetry: () => refrescarTodo(ref),
        builder: (pagos) => _contenido(context, ref, lotes.data, pagos.data),
      ),
    );
  }

  Widget _resumen({required String titulo, required double monto, required String detalle, required IconData icono, Color? colorMonto, Color fondoIcono = AppColors.mintWash}) =>
      SoftCard(
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(money(monto), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: colorMonto)),
              const SizedBox(height: 2),
              Text(detalle, style: const TextStyle(fontSize: 13, color: AppColors.primary)),
            ]),
          ),
          CircleAvatar(radius: 26, backgroundColor: fondoIcono, child: Icon(icono, color: AppColors.primary)),
        ]),
      );

  Widget _contenido(BuildContext context, WidgetRef ref, List<Lote> lotes, List<Pago> pagos) {
    final productor = ref.watch(sessionProvider);
    final aceptados = lotes.where((l) => l.estado == 'aceptado').length;
    final acreditado = round2(lotes.fold(0.0, (s, l) => s + l.valor));
    final pagado = round2(pagos.fold(0.0, (s, p) => s + p.monto));
    final saldo = round2(acreditado - pagado);
    final cubierto = acreditado > 0 ? (pagado / acreditado).clamp(0.0, 1.0) : 0.0;

    return RefreshIndicator(
      onRefresh: () async => refrescarTodo(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (productor != null)
            SoftCard(
              child: Row(children: [
                CircleAvatar(radius: 28, backgroundColor: AppColors.primaryContainer,
                    child: Text(iniciales(productor.nombre), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(productor.nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Row(children: [
                      const Icon(Icons.badge_outlined, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text('Productor ${productor.codigo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant)),
                    ]),
                  ]),
                ),
              ]),
            ),
          const SizedBox(height: 20),
          const SectionTitle(Icons.account_balance_wallet_outlined, 'Resumen financiero'),
          const SizedBox(height: 12),
          _resumen(titulo: 'Total acreditado', monto: acreditado, detalle: '$aceptados lote${aceptados == 1 ? '' : 's'} aceptado${aceptados == 1 ? '' : 's'}', icono: Icons.receipt_long_outlined, fondoIcono: AppColors.surfaceContainer),
          const SizedBox(height: 12),
          _resumen(titulo: 'Total pagado', monto: pagado, detalle: '${pagos.length} pago${pagos.length == 1 ? '' : 's'} recibido${pagos.length == 1 ? '' : 's'}', icono: Icons.check_circle_outline),
          const SizedBox(height: 12),
          SoftCard(
            color: AppColors.surfaceHigh,
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.pending_actions, size: 18, color: AppColors.onSurfaceVariant),
                    const SizedBox(width: 6),
                    const Expanded(child: Text('Saldo pendiente por cobrar', style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant))),
                  ]),
                  const SizedBox(height: 6),
                  Text(money(saldo), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: saldo > 0 ? AppColors.primary : AppColors.onSurface)),
                  const SizedBox(height: 6),
                  Pill(saldo > 0 ? 'POR ABONAR' : 'AL DÍA', bg: saldo > 0 ? AppColors.peach : AppColors.secondaryContainer, fg: saldo > 0 ? AppColors.amberText : AppColors.onSecondaryContainer),
                ]),
              ),
              const CircleAvatar(radius: 28, backgroundColor: AppColors.primary, child: Icon(Icons.hourglass_bottom, color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Row(children: [
                const Expanded(child: Text('Progreso de cobro', style: TextStyle(fontWeight: FontWeight.w700))),
                Text('${(cubierto * 100).toStringAsFixed(1)} % cubierto', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: cubierto, minHeight: 10, backgroundColor: AppColors.surfaceHigh, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Cobrado: ${money(pagado)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text('Por cobrar: ${money(saldo)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ]),
          ),
          const SizedBox(height: 24),
          SectionTitle(Icons.history, 'Historial de pagos',
              trailing: Text('${pagos.length} registro${pagos.length == 1 ? '' : 's'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant))),
          const SizedBox(height: 12),
          if (pagos.isEmpty)
            const SizedBox(height: 240, child: EmptyState(Icons.payments_outlined, 'Todavía no ha recibido pagos.'))
          else
            for (final p in pagos)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SoftCard(
                  child: Row(children: [
                    const CircleAvatar(radius: 24, backgroundColor: AppColors.secondaryContainer, child: Icon(Icons.account_balance, color: AppColors.onSecondaryContainer)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Flexible(child: Text(p.nota.isEmpty ? 'Pago recibido' : p.nota, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                          const SizedBox(width: 6),
                          const Pill('Pagado', bg: AppColors.secondaryContainer, fg: AppColors.onSecondaryContainer),
                        ]),
                        const SizedBox(height: 2),
                        Text(fechaHora(p.fecha), style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                      ]),
                    ),
                    Text(money(p.monto), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
        ],
      ),
    );
  }
}
