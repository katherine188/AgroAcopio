import 'package:intl/intl.dart';

final _num = NumberFormat('#,##0.00', 'es');
final _corto = NumberFormat('#,##0.##', 'es');
final _hora = DateFormat('dd/MM/yyyy HH:mm');

/// Número sin decimales innecesarios (para cifras grandes con la unidad aparte).
String numCorto(double n) => _corto.format(n);
String money(double n) => '\$ ${_num.format(n)}';
String kgText(double n) => '${_num.format(n)} kg';

/// 'YYYY-MM-DD ...' → 'dd/MM/yyyy'
String fechaCorta(String s) {
  if (s.length < 10) return '—';
  final p = s.substring(0, 10).split('-');
  return '${p[2]}/${p[1]}/${p[0]}';
}

String fechaHora(String s) {
  final d = DateTime.tryParse(s);
  return d == null ? '—' : _hora.format(d.toLocal());
}

String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
