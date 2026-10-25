//nomes em portugues para datas (evita depender do pacote intl)
const List<String> nomesMeses = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];

//indice 0 = segunda (DateTime.weekday - 1)
const List<String> diasSemana = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

String nomeMes(DateTime d) => nomesMeses[d.month - 1];
String abreviacaoMes(DateTime d) => nomeMes(d).substring(0, 3).toUpperCase();
String abreviacaoDia(DateTime d) => diasSemana[d.weekday - 1];