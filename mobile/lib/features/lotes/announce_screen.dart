import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../shared/widgets.dart';

class AnnounceScreen extends ConsumerStatefulWidget {
  const AnnounceScreen({super.key});
  @override
  ConsumerState<AnnounceScreen> createState() => _AnnounceScreenState();
}

class _AnnounceScreenState extends ConsumerState<AnnounceScreen> {
  final _cantidad = TextEditingController();
  String? _productoId;
  DateTime? _fecha;
  bool _otraFecha = false;
  final List<XFile> _fotos = [];
  final Map<String, String?> _errs = {};
  bool _busy = false;

  static DateTime get _hoy {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final f = await showDatePicker(
      context: context,
      initialDate: _fecha ?? _hoy,
      firstDate: _hoy,
      lastDate: _hoy.add(const Duration(days: 365)),
    );
    if (f != null) setState(() { _fecha = f; _otraFecha = true; });
  }

  Future<void> _agregarFotos() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isEmpty) return;
    final libres = 3 - _fotos.length;
    setState(() {
      _fotos.addAll(picked.take(libres));
      _errs['fotos'] = picked.length > libres ? 'Máximo 3 fotos.' : null;
    });
  }

  bool _validar() {
    final cant = double.tryParse(_cantidad.text.trim().replaceAll(',', '.'));
    setState(() {
      _errs['producto'] = _productoId == null ? 'Seleccione el producto.' : null;
      _errs['cantidad'] = _cantidad.text.trim().isEmpty
          ? 'Ingrese la cantidad estimada.'
          : (cant == null ? 'Ingrese un número válido.' : (cant <= 0 ? 'La cantidad debe ser mayor que cero.' : null));
      _errs['fecha'] = _fecha == null
          ? 'Seleccione la fecha prevista de llegada.'
          : (_fecha!.isBefore(_hoy) ? 'La fecha no puede ser anterior a hoy.' : null);
    });
    return _errs['producto'] == null && _errs['cantidad'] == null && _errs['fecha'] == null;
  }

  Future<void> _enviar() async {
    if (!_validar()) return;
    setState(() => _busy = true);
    try {
      final pb = ref.read(pbProvider);
      final files = <http.MultipartFile>[
        for (final f in _fotos) await http.MultipartFile.fromPath('fotos', f.path, filename: f.name),
      ];
      final rec = await pb.collection('lotes').create(body: {
        'producto': _productoId,
        'productor': ref.read(sessionProvider)!.id,
        'cantidad_estimada_kg': double.parse(_cantidad.text.trim().replaceAll(',', '.')),
        'fecha_prevista_llegada': ymd(_fecha!),
      }, files: files);
      refrescarTodo(ref);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const CircleAvatar(radius: 28, backgroundColor: AppColors.secondaryContainer, child: Icon(Icons.check, color: AppColors.onSecondaryContainer, size: 32)),
          title: const Text('Entrega anunciada'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('El código de su lote es:'),
            const SizedBox(height: 8),
            Text(rec.getStringValue('codigo'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
          ]),
          actions: [FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(140, 44)), onPressed: () => Navigator.pop(c), child: const Text('Aceptar'))],
        ),
      );
      _cantidad.clear();
      setState(() { _productoId = null; _fecha = null; _otraFecha = false; _fotos.clear(); _errs.clear(); });
      ref.read(tabProvider.notifier).state = 0;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _tituloTarjeta(String t, [String? derecha]) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Expanded(child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          if (derecha != null) Text(derecha, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
        ]),
      );

  Widget _opcionFecha({required bool activa, required String etiqueta, required String titulo, required String detalle, required IconData icono, required VoidCallback onTap}) =>
      Expanded(
        child: Material(
          color: activa ? AppColors.mintWash : AppColors.surfaceLow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: activa ? AppColors.primary : Colors.transparent, width: 1.5)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(etiqueta, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: AppColors.primary))),
                  Icon(icono, size: 18, color: AppColors.primary),
                ]),
                const SizedBox(height: 8),
                Text(titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text(detalle, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
              ]),
            ),
          ),
        ),
      );

  Widget _ranura(int i) {
    if (i < _fotos.length) {
      return Stack(fit: StackFit.expand, children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(File(_fotos[i].path), fit: BoxFit.cover)),
        Positioned(
          right: 4, top: 4,
          child: InkWell(
            onTap: () => setState(() { _fotos.removeAt(i); _errs['fotos'] = null; }),
            child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white)),
          ),
        ),
      ]);
    }
    final primera = i == _fotos.length;
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _busy ? null : _agregarFotos,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircleAvatar(radius: 20, backgroundColor: primera ? AppColors.mintWash : Colors.transparent,
              child: Icon(primera ? Icons.add_a_photo_outlined : Icons.add, color: AppColors.primary)),
          const SizedBox(height: 4),
          Text(primera ? 'Agregar' : 'Opcional', style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final online = ref.watch(onlineProvider);
    final manana = _hoy.add(const Duration(days: 1));

    return AsyncView<Loaded<List<Producto>>>(
      value: ref.watch(productosProvider),
      onRetry: () => ref.invalidate(productosProvider),
      builder: (res) => ListView(padding: const EdgeInsets.all(16), children: [
        if (!online)
          SoftCard(
            color: AppColors.peach,
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.cloud_off, color: AppColors.amberText),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Envío sujeto a conexión', style: TextStyle(fontWeight: FontWeight.w700)),
                Text('El código del lote lo genera el servidor, por eso sin conexión no se puede enviar el anuncio.'),
              ])),
            ]),
          ),
        if (!online) const SizedBox(height: 12),
        const Align(alignment: Alignment.centerLeft, child: Pill('Entrega al centro de acopio', bg: AppColors.mintWash, fg: AppColors.primary, icon: Icons.circle)),
        const SizedBox(height: 8),
        const Text('Anunciar nueva entrega', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Avisa qué vas a llevar y cuándo, para que el centro te espere.', style: TextStyle(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 16),

        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _tituloTarjeta('Producto agrícola', 'Obligatorio'),
            DropdownButtonFormField<String>(
              initialValue: _productoId,
              isExpanded: true,
              decoration: InputDecoration(hintText: 'Seleccione el producto', errorText: _errs['producto'], prefixIcon: const Icon(Icons.eco_outlined, color: AppColors.primary)),
              items: [for (final p in res.data) DropdownMenuItem(value: p.id, child: Text(p.nombre))],
              onChanged: (v) => setState(() => _productoId = v),
            ),
          ]),
        ),
        const SizedBox(height: 12),

        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _tituloTarjeta('Cantidad estimada de carga'),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _cantidad,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(hintText: '0', errorText: _errs['cantidad'], prefixIcon: const Icon(Icons.scale_outlined, color: AppColors.onSurfaceVariant), suffixText: 'kg'),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              const Text('Rápido:  ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
              for (final n in const [500, 1200, 2500, 4000])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(numCorto(n.toDouble())),
                    backgroundColor: AppColors.surfaceHigh,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onPressed: () => setState(() { _cantidad.text = '$n'; _errs['cantidad'] = null; }),
                  ),
                ),
            ]),
          ]),
        ),
        const SizedBox(height: 12),

        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _tituloTarjeta('Fecha prevista de entrega'),
            Row(children: [
              _opcionFecha(
                activa: !_otraFecha && _fecha != null,
                etiqueta: 'RECOMENDADO', titulo: 'Mañana', detalle: fechaCorta(ymd(manana)), icono: Icons.check_circle_outline,
                onTap: () => setState(() { _fecha = manana; _otraFecha = false; _errs['fecha'] = null; }),
              ),
              const SizedBox(width: 12),
              _opcionFecha(
                activa: _otraFecha,
                etiqueta: 'OTRA FECHA', titulo: _otraFecha && _fecha != null ? fechaCorta(ymd(_fecha!)) : 'Elegir día',
                detalle: 'Desde hoy en adelante', icono: Icons.calendar_today_outlined,
                onTap: _elegirFecha,
              ),
            ]),
            if (_errs['fecha'] != null)
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(_errs['fecha']!, style: const TextStyle(color: AppColors.error, fontSize: 12))),
          ]),
        ),
        const SizedBox(height: 12),

        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Fotos del lote', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text('Opcional · hasta 3 fotos', style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
              ])),
              Pill('${_fotos.length} de 3 listas', bg: AppColors.mintWash, fg: AppColors.primary),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              for (var i = 0; i < 3; i++) Expanded(child: Padding(padding: EdgeInsets.only(right: i < 2 ? 8 : 0), child: AspectRatio(aspectRatio: 1, child: _ranura(i)))),
            ]),
            if (_errs['fotos'] != null)
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(_errs['fotos']!, style: const TextStyle(color: AppColors.error, fontSize: 12))),
          ]),
        ),
        const SizedBox(height: 16),

        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
          onPressed: online && !_busy ? _enviar : null,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.send_outlined, size: 20),
            const SizedBox(width: 10),
            Text(_busy ? 'Enviando…' : 'Enviar anuncio de entrega'),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward, size: 20),
          ]),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
