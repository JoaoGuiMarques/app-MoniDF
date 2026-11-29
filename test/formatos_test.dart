import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/servicos/formatos.dart';

void main() {
  test('dataParaBanco e dataDoBanco', () {
    expect(dataParaBanco(DateTime(2026, 10, 9)), '2026-10-09');
    expect(dataDoBanco('2026-10-09'), DateTime(2026, 10, 9));
  });

  test('horaParaTela', () {
    expect(horaParaTela('08:00'), '8:00');
    expect(horaParaTela('08:00:00'), '8:00');
    expect(horaParaTela('18:45'), '18:45');
  });

  test('horaParaBanco', () {
    expect(horaParaBanco('8:00'), '08:00');
    expect(horaParaBanco('8h'), '08:00');
    expect(horaParaBanco('14h'), '14:00');
    expect(horaParaBanco('18:45'), '18:45');
  });
}
