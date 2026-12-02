import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../shared/widgets.dart';
import 'lote_detail_screen.dart';

const _puntoEstado = {
  'anunciado': AppColors.primaryContainer,
  'recibido': Color(0xFF64748B),
  'en_control': Color(0xFFF59E0B),
  'aceptado': AppColors.primary,
  'rechazado': Color(0xFFEF4444),
  'cancelado': Color(0xFF94A3B8),
};

class LotesScreen extends ConsumerStatefulWidget {
  const LotesScreen({super.key});
  @override
  ConsumerState<LotesScreen> createState() => _LotesScreenState();
}

class _LotesScreenState extends ConsumerState<LotesScreen> {
  String? _filtro; // null = todas las etapas

  @override
  Widget build(BuildContext context) {
    final productor = ref.watch(sessionProvider);
    final productos = {for (final p in ref.watch(productosProvider).valueOrNull?.data ?? <Producto>[]) p.id: p.nombre};

    return AsyncView<Loaded<List<Lote>>>(
      value: ref.watch(lotesProvider),
      onRetry: () => ref.invalidate(lotesProvider),
      builder: (res) {
        final todos = res.data;
        final lista = todos.where((l) => _filtro == null || l.estado == _filtro).toList();
        final activos = todos.where((l) => const ['anunciado', 'recibido', 'en_control'].contains(l.estado)).length;
        final pesado = todos.where((l) => l.pesado).fold(0.0, (s, l) => s + l.neto);
        int cuenta(String e) => todos.where((l) => l.estado == e).length;

        return RefreshIndicator(
          onRefresh: () async => refrescarTodo(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (productor != null)
                SoftCard(
                  child: Row(children: [
                    CircleAvatar(radius: 24, backgroundColor: AppColors.primaryContainer,
                        child: Text(iniciales(productor.nombre), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Flexible(child: Text(productor.nombre, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, size: 16, color: AppColors.primary),
                        ]),
                        const SizedBox(height: 4),
                        Pill('Código: ${productor.codigo}', bg: AppColors.surfaceHigh, fg: AppColors.onSurfaceVariant),
                      ]),
                    ),
                  ]),
                ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _Stat(Icons.assignment_turned_in_outlined, 'Lotes activos', '$activos', 'en proceso')),
                const SizedBox(width: 12),
                Expanded(child: _Stat(Icons.scale_outlined, 'Total pesado', numCorto(pesado), 'kg', tono: AppColors.peach)),
              ]),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _Chip(label: 'Todos', cantidad: todos.length, selected: _filtro == null, onTap: () => setState(() => _filtro = null)),
                  for (final e in nombreEstado.entries)
                    _Chip(label: e.value, cantidad: cuenta(e.key), punto: _puntoEstado[e.key], selected: _filtro == e.key, onTap: () => setState(() => _filtro = e.key)),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                const Expanded(child: Text('Lotes registrados', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                Pill('${lista.length} de ${todos.length}', bg: AppColors.secondaryContainer, fg: AppColors.onSecondaryContainer),
              ]),
              const SizedBox(height: 12),
              if (todos.isEmpty)
                const SizedBox(height: 320, child: EmptyState(Icons.inventory_2_outlined, 'Todavía no tiene lotes.\nAnuncie su primera entrega en la pestaña "Anunciar".'))
              else if (lista.isEmpty)
                const SizedBox(height: 320, child: EmptyState(Icons.filter_alt_off, 'No hay lotes en esta etapa.'))
              else
                for (final l in lista)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LoteCard(
                      lote: l,
                      producto: productos[l.productoId] ?? 'Producto',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LoteDetailScreen(loteId: l.id))),
                    ),
                  ),
              const SizedBox(height: 4),
              SoftCard(
                color: AppColors.surfaceLow,
                child: const Row(children: [
                  Icon(Icons.sync, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(child: Text('Cuando el centro cambia la etapa de un lote, la verás aquí al instante, sin refrescar.',
                      style: TextStyle(color: AppColors.onSurfaceVariant))),
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.titulo, this.valor, this.unidad, {this.tono = AppColors.secondaryContainer});
  final IconData icon;
  final String titulo, valor, unidad;
  final Color tono;

  @override
  Widget build(BuildContext context) => SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 20, backgroundColor: tono, child: Icon(icon, size: 20, color: AppColors.onSurface)),
          const SizedBox(height: 10),
          Text(titulo, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(valor, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(width: 4),
            Flexible(child: Text(unidad, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant))),
          ]),
        ]),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.cantidad, required this.selected, required this.onTap, this.punto});
  final String label;
  final int cantidad;
  final bool selected;
  final VoidCallback onTap;
  final Color? punto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Material(
          color: selected ? AppColors.primary : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                if (selected) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.check, size: 16, color: Colors.white))
                else if (punto != null) Padding(padding: const EdgeInsets.only(right: 6), child: CircleAvatar(radius: 4, backgroundColor: punto)),
                Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : AppColors.onSurface)),
                const SizedBox(width: 6),
                Text('$cantidad', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: selected ? Colors.white70 : AppColors.onSurfaceVariant)),
              ]),
            ),
          ),
        ),
      );
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.valor, {this.unidad, this.color});
  final String label, valor;
  final String? unidad;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color ?? AppColors.onSurfaceVariant)),
        const SizedBox(height: 2),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Flexible(child: Text(valor, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color))),
          if (unidad != null) Padding(padding: const EdgeInsets.only(left: 4), child: Text(unidad!, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant))),
        ]),
      ]);
}

/// Tarjeta de lote: datos clave según la etapa en que se encuentra.
class LoteCard extends StatelessWidget {
  const LoteCard({super.key, required this.lote, required this.producto, required this.onTap});
  final Lote lote;
  final String producto;
  final VoidCallback onTap;

  Widget _metricas() {
    switch (lote.estado) {
      case 'aceptado':
        return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
          _Metric('Peso verificado', numCorto(lote.neto), unidad: 'kg'),
          _Metric('Calidad / tarifa', '${lote.calidad} · ${money(lote.precioKg)}/kg'),
          _Metric('Valor', money(lote.valor), color: AppColors.primary),
        ]);
      case 'rechazado':
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _Metric('Volumen presentado', numCorto(lote.cantidadEstimada), unidad: 'kg', color: AppColors.redText)),
          Expanded(child: _Metric('Causal de rechazo', lote.motivo.isEmpty ? '—' : lote.motivo, color: AppColors.redText)),
        ]);
      case 'recibido':
      case 'en_control':
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _Metric('Peso neto', numCorto(lote.neto), unidad: 'kg')),
          Expanded(child: _Metric('Llegada', fechaCorta(lote.fechaPrevista))),
        ]);
      default:
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _Metric('Peso estimado', numCorto(lote.cantidadEstimada), unidad: 'kg')),
          Expanded(child: _Metric('Llegada prevista', fechaCorta(lote.fechaPrevista))),
        ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rechazado = lote.estado == 'rechazado';
    return SoftCard(
      onTap: onTap,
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
              Text('#${lote.codigo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              Text(producto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ]),
          ),
          const CircleAvatar(radius: 18, backgroundColor: AppColors.surfaceContainer, child: Icon(Icons.chevron_right, color: AppColors.onSurface)),
        ]),
        const SizedBox(height: 12),
        Panel(color: rechazado ? const Color(0xFFFFF1F0) : AppColors.surfaceLow, child: _metricas()),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          EstadoBadge(lote.estado, texto: lote.estado == 'aceptado' ? 'Pesado y clasificado' : null),
          const Text('Ver detalle', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.primary)),
        ]),
      ]),
    );
  }
}
