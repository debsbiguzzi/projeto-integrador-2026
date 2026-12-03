import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

const int kPrazoMax = 90;
const double kComissao = 0.5;
const double kBreakpoint = 760;
const String kVersaoPolitica = '1.0';

final NumberFormat _fmtBrl = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
String brl(num v) => _fmtBrl.format(v);
DateTime ago(int d) => DateTime.now().subtract(Duration(days: d));
int dias(DateTime t) => DateTime.now().difference(t).inDays;
String diasTxt(int d) => '$d ${d == 1 ? 'dia' : 'dias'}';
bool estreito(BuildContext c) => MediaQuery.sizeOf(c).width <= kBreakpoint;

String? obrigatorio(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Preencha este campo.' : null;

double? lerValor(String s) {
  var t = s.trim();
  if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(t);
}

String? validarTelefone(String? v) {
  final digitos = (v ?? '').replaceAll(RegExp(r'\D'), '');
  if (digitos.isEmpty) return 'Preencha este campo.';
  if (digitos.length < 10 || digitos.length > 13) return 'Telefone inválido. Inclua o DDD.';
  return null;
}
