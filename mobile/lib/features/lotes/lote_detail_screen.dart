import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../shared/widgets.dart';

class LoteDetailScreen extends ConsumerStatefulWidget {
  const LoteDetailScreen({super.key, required this.loteId});
  final String loteId;
  @override
  ConsumerState<LoteDetailScreen> createState() => _LoteDetailScreenState();
}

class _LoteDetailScreenState extends ConsumerState<LoteDetailScreen> {
  bool _busy = false;

  Future<void> _cancelar(Lote lote) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cancelar anuncio'),
        content: Text('¿Cancelar el anuncio del lote ${lote.codigo}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(140, 44), backgroundColor: AppColors.error), onPressed: () => Navigator.pop(c, true), child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(pbProvider).collection('lotes').update(lote.id, body: {'estado': 'cancelado'});
      refrescarTodo(ref);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches = (ref.watch(lotesProvider).valueOrNull?.data ?? <Lote>[]).where((l) => l.id == widget.loteId);
    final online = ref.watch(onlineProvider);
    final productos = {for (final p in ref.watch(productosProvider).valueOrNull?.data ?? <Producto>[]) p.id: p.nombre};
    final eventos = (ref.watch(eventosProvider).valueOrNull?.data ?? <Evento>[]).where((e) => e.loteId == widget.loteId).toList();

    return Scaffold(
      body: Column(children: [
        AgroHeader(title: 'Detalle de lote', online: online, onBack: () => Navigator.of(context).pop()),
        Expanded(
          child: matches.isEmpty
              ? const EmptyState(Icons.search_off, 'No se encontró el lote.')
              : _contenido(matches.first, productos[matches.first.productoId] ?? 'Producto', eventos, online),
        ),
      ]),
    );
  }

  Widget _fila(IconData icon, String k, Widget v) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(children: [
            Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(child: Text(k, style: const TextStyle(color: AppColors.onSurfaceVariant))),
            v,
          ]),
        ),
      );

  Widget _valor(String t) => Text(t, style: const TextStyle(fontWeight: FontWeight.w700));
  Widget _pendiente(String t, {bool amber = false}) =>
      Pill(t, bg: amber ? AppColors.peach : AppColors.surfaceHigh, fg: amber ? AppColors.amberText : AppColors.onSurface);

  /// Pasos del proceso del lote según el flujo real: el último depende de cómo terminó.
  List<(String estado, String titulo, String detalle)> _pasos(Lote l) {
    if (l.estado == 'cancelado') {
      return [('anunciado', 'Anunciado', 'Código generado por el servidor'), ('cancelado', 'Cancelado', 'Anuncio cancelado antes de llegar')];
    }
    final fin = l.estado == 'rechazado' ? 'rechazado' : 'aceptado';
    return [
      ('anunciado', 'Anunciado', 'Código generado por el servidor'),
      ('recibido', 'Recibido', 'Pesaje y descuento del recipiente'),
      ('en_control', 'En control', 'Revisión de calidad'),
      (fin, fin == 'rechazado' ? 'Rechazado' : 'Aceptado', fin == 'rechazado' ? 'No pasó el control, no se paga' : 'Calidad y precio por kilo fijados'),
    ];
  }

  Widget _traza(Lote l, List<Evento> eventos) {
    final pasos = _pasos(l);
    final porEstado = {for (final e in eventos) e.nuevo: e};
    final hechos = pasos.where((p) => porEstado.containsKey(p.$1)).length;
    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(Icons.timeline, 'Trazabilidad del proceso',
            trailing: Text('$hechos de ${pasos.length} pasos', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary))),
        const SizedBox(height: 16),
        for (var i = 0; i < pasos.length; i++) ...[
          Builder(builder: (_) {
            final p = pasos[i];
            final ev = porEstado[p.$1];
            final hecho = ev != null;
            final malo = hecho && (p.$1 == 'rechazado' || p.$1 == 'cancelado');
            return IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: malo ? AppColors.redBg : (hecho ? AppColors.primary : AppColors.surfaceHigh),
                    child: Icon(malo ? Icons.close : (hecho ? Icons.check : Icons.more_horiz), size: 16, color: malo ? AppColors.redText : (hecho ? Colors.white : AppColors.onSurfaceVariant)),
                  ),
                  if (i < pasos.length - 1) Expanded(child: Container(width: 2, color: hecho ? AppColors.secondaryContainer : AppColors.surfaceHigh)),
                ]),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text('${i + 1}. ${p.$2}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                        Pill(hecho ? 'Completado' : 'Pendiente',
                            bg: malo ? AppColors.redBg : (hecho ? AppColors.secondaryContainer : AppColors.surfaceHigh),
                            fg: malo ? AppColors.redText : (hecho ? AppColors.onSecondaryContainer : AppColors.onSurfaceVariant)),
                      ]),
                      const SizedBox(height: 2),
                      Text(hecho ? '${fechaHora(ev.fecha)} · ${p.$3}' : p.$3, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                    ]),
                  ),
                ),
              ]),
            );
          }),
        ],
      ]),
    );
  }

  Widget _contenido(Lote l, String producto, List<Evento> eventos, bool online) {
    final anuncio = eventos.where((e) => e.nuevo == 'anunciado');
    return ListView(padding: const EdgeInsets.all(16), children: [
      SoftCard(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('LOTE REGISTRADO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text('#${l.codigo}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              EstadoBadge(l.estado),
              const SizedBox(height: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(online ? Icons.wifi : Icons.wifi_off, size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(online ? 'En línea' : 'Sin conexión', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant)),
              ]),
            ]),
          ]),
          if (anuncio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('Registrado: ${fechaHora(anuncio.first.fecha)}', style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant)),
            ]),
          ],
          const SizedBox(height: 14),
          Panel(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Expanded(child: Row(children: [
                const CircleAvatar(radius: 18, backgroundColor: Colors.white, child: Icon(Icons.eco_outlined, size: 18, color: AppColors.primary)),
                const SizedBox(width: 10),
                Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Producto', style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
                  Text(producto, style: const TextStyle(fontWeight: FontWeight.w700)),
                ])),
              ])),
              Expanded(child: Row(children: [
                const CircleAvatar(radius: 18, backgroundColor: Colors.white, child: Icon(Icons.scale_outlined, size: 18, color: AppColors.primary)),
                const SizedBox(width: 10),
                Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Est. carga', style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant)),
                  Text(kgText(l.cantidadEstimada), style: const TextStyle(fontWeight: FontWeight.w700)),
                ])),
              ])),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      SoftCard(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionTitle(Icons.checklist, 'Ficha técnica del lote',
              trailing: l.estado == 'aceptado' ? const Pill('VERIFICADO', bg: AppColors.surfaceHigh, fg: AppColors.onSurface) : null),
          const SizedBox(height: 14),
          _fila(Icons.eco_outlined, 'Producto', _valor(producto)),
          _fila(Icons.shopping_bag_outlined, 'Cantidad estimada', _valor(kgText(l.cantidadEstimada))),
          _fila(Icons.event_outlined, 'Llegada prevista', _valor(fechaCorta(l.fechaPrevista))),
          _fila(Icons.hourglass_empty, 'Peso neto final', l.pesado ? _valor(kgText(l.neto)) : _pendiente('Pendiente de pesaje', amber: true)),
          _fila(Icons.star_outline, 'Calidad asignada', l.estado == 'aceptado' ? _valor('Calidad ${l.calidad}') : _pendiente(l.estado == 'rechazado' || l.estado == 'cancelado' ? 'No aplica' : 'Pendiente (A, B o C)')),
          _fila(Icons.payments_outlined, 'Precio por kilo', l.estado == 'aceptado' ? _valor(money(l.precioKg)) : _valor('—')),
          _fila(Icons.receipt_long_outlined, 'Valor del lote', l.estado == 'aceptado' ? _valor(money(l.valor)) : _valor('—')),
          if (l.estado == 'rechazado')
            Panel(
              color: const Color(0xFFFFF1F0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Motivo del rechazo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.redText)),
                const SizedBox(height: 4),
                Text(l.motivo.isEmpty ? '—' : l.motivo),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      _traza(l, eventos),
      if (l.estado == 'anunciado') ...[
        const SizedBox(height: 16),
        const Text('Puedes cancelar este lote mientras no haya llegado al centro de acopio.',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.errorContainer, foregroundColor: const Color(0xFF93000A), minimumSize: const Size.fromHeight(56)),
          onPressed: online && !_busy ? () => _cancelar(l) : null,
          icon: const Icon(Icons.cancel_outlined),
          label: Text(_busy ? 'Cancelando…' : 'Cancelar anuncio'),
        ),
        if (!online)
          const Padding(padding: EdgeInsets.only(top: 8), child: Text('Sin conexión: no se puede cancelar ahora.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.amberText, fontWeight: FontWeight.w600))),
      ],
      const SizedBox(height: 16),
    ]);
  }
}
