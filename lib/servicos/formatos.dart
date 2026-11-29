//'2026-10-09' <-> DateTime
String dataParaBanco(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dataDoBanco(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

//'08:00:00' -> '8:00' (como nas telas)
String horaParaTela(String t) {
  final p = t.split(':');
  return '${int.parse(p[0])}:${p[1]}';
}

//'8:00' ou '8h' -> '08:00' (formato guardado no banco)
String horaParaBanco(String t) {
  final limpo = t.replaceAll('h', ':00').replaceAll('::', ':');
  final p = limpo.split(':');
  return '${p[0].padLeft(2, '0')}:${p.length > 1 ? p[1].padLeft(2, '0') : '00'}';
}
