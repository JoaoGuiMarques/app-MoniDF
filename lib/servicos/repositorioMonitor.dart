import 'firebaseCliente.dart';
import 'formatos.dart';
import 'repositorioPerfil.dart';

class RepositorioMonitor {
  static const _diasNumero = {'SEG': 1, 'TER': 2, 'QUA': 3, 'QUI': 4, 'SEX': 5};
  static const _diasNome = {1: 'SEG', 2: 'TER', 3: 'QUA', 4: 'QUI', 5: 'SEX'};

  //grava a disponibilidade: disciplinas (ids), dias ('SEG'...) e horarios ('8h'...)
  static Future<void> salvar({
    required List<String> disciplinaIds,
    required Iterable<String> dias,
    required Iterable<String> horarios,
  }) async {
    final perfil = await RepositorioPerfil.meuPerfil();
    final horas = {for (final h in horarios) horaParaBanco(h)}.toList()..sort();
    final diasNum = {for (final d in dias) _diasNumero[d]!}.toList()..sort();

    final lote = bd.batch();
    //copia publica: e o que os alunos enxergam (nome e foto, sem e-mail/telefone)
    lote.set(bd.collection('monitores').doc(uidAtual), {
      'nome': perfil['nome'],
      'foto_url': perfil['foto_url'],
      'disciplina_ids': disciplinaIds,
      'dias': diasNum,
      'horarios': horas,
    });
    lote.update(bd.collection('perfis').doc(uidAtual), {'e_monitor': true});
    await lote.commit();
  }

  //o que o monitor ja tinha salvo (para a tela abrir preenchida)
  static Future<({List<String> disciplinaIds, Set<String> dias, Set<String> horarios})>
      atual() async {
    final doc = await bd.collection('monitores').doc(uidAtual).get();
    final d = doc.data();
    if (d == null) {
      return (disciplinaIds: <String>[], dias: <String>{}, horarios: <String>{});
    }

    final dias = <String>{
      for (final n in List<int>.from(d['dias'] ?? []))
        if (_diasNome[n] != null) _diasNome[n]!,
    };
    final horarios = <String>{};
    for (final h in List<String>.from(d['horarios'] ?? [])) {
      final p = h.split(':');
      if (p[1] == '00') horarios.add('${int.parse(p[0])}h');
    }
    return (
      disciplinaIds: List<String>.from(d['disciplina_ids'] ?? []),
      dias: dias,
      horarios: horarios,
    );
  }
}
