import 'package:pocketbase/pocketbase.dart';

const factorCalidad = {'A': 1.0, 'B': 0.7, 'C': 0.4};
const nombreEstado = {
  'anunciado': 'Anunciado',
  'recibido': 'Recibido',
  'en_control': 'En control',
  'aceptado': 'Aceptado',
  'rechazado': 'Rechazado',
  'cancelado': 'Cancelado',
};

double round2(double x) => (x * 100).roundToDouble() / 100;

class Productor {
  const Productor({required this.id, required this.nombre, required this.telefono, required this.codigo});
  final String id, nombre, telefono, codigo;

  factory Productor.fromRecord(RecordModel r) => Productor(
      id: r.id,
      nombre: r.getStringValue('nombre'),
      telefono: r.getStringValue('telefono'),
      codigo: r.getStringValue('codigo'));
  factory Productor.fromJson(Map<String, dynamic> j) => Productor(
      id: j['id'], nombre: j['nombre'], telefono: j['telefono'], codigo: j['codigo']);
  Map<String, dynamic> toJson() => {'id': id, 'nombre': nombre, 'telefono': telefono, 'codigo': codigo};
}

class Producto {
  const Producto({required this.id, required this.nombre, required this.precio, required this.vidaUtil});
  final String id, nombre;
  final double precio;
  final int vidaUtil;

  factory Producto.fromRecord(RecordModel r) => Producto(
      id: r.id,
      nombre: r.getStringValue('nombre'),
      precio: r.getDoubleValue('precio_vigente_kg'),
      vidaUtil: r.getIntValue('vida_util_dias'));
}

class Lote {
  const Lote({
    required this.id, required this.codigo, required this.estado, required this.productoId,
    required this.cantidadEstimada, required this.fechaPrevista, required this.pesoBruto,
    required this.pesoRecipiente, required this.calidad, required this.precioKg, required this.motivo,
  });
  final String id, codigo, estado, productoId, fechaPrevista, calidad, motivo;
  final double cantidadEstimada, pesoBruto, pesoRecipiente, precioKg;

  factory Lote.fromRecord(RecordModel r) => Lote(
      id: r.id,
      codigo: r.getStringValue('codigo'),
      estado: r.getStringValue('estado'),
      productoId: r.getStringValue('producto'),
      cantidadEstimada: r.getDoubleValue('cantidad_estimada_kg'),
      fechaPrevista: r.getStringValue('fecha_prevista_llegada'),
      pesoBruto: r.getDoubleValue('peso_bruto_kg'),
      pesoRecipiente: r.getDoubleValue('peso_recipiente_kg'),
      calidad: r.getStringValue('calidad'),
      precioKg: r.getDoubleValue('precio_kg_congelado'),
      motivo: r.getStringValue('motivo_rechazo'));

  // Calculados, nunca guardados.
  double get neto => round2(pesoBruto - pesoRecipiente);
  bool get pesado => pesoBruto > 0;
  double get valor => estado == 'aceptado' && factorCalidad.containsKey(calidad)
      ? round2(neto * precioKg * factorCalidad[calidad]!)
      : 0;
}

class Evento {
  const Evento({required this.id, required this.loteId, required this.anterior, required this.nuevo, required this.fecha});
  final String id, loteId, anterior, nuevo, fecha;

  factory Evento.fromRecord(RecordModel r) => Evento(
      id: r.id,
      loteId: r.getStringValue('lote'),
      anterior: r.getStringValue('estado_anterior'),
      nuevo: r.getStringValue('estado_nuevo'),
      fecha: r.getStringValue('fecha'));
}

class Pago {
  const Pago({required this.id, required this.monto, required this.fecha, required this.nota});
  final String id, fecha, nota;
  final double monto;

  factory Pago.fromRecord(RecordModel r) => Pago(
      id: r.id,
      monto: r.getDoubleValue('monto'),
      fecha: r.getStringValue('fecha'),
      nota: r.getStringValue('nota'));
}
