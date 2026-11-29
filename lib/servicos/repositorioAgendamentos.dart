import 'package:cloud_firestore/cloud_firestore.dart';
import 'erros.dart';
import 'firebaseCliente.dart';
import 'formatos.dart';

class RepositorioAgendamentos {
  static bool _futuro(DateTime dia, String hora, DateTime agora) {
    final p = hora.split(':');
    final quando = DateTime(dia.year, dia.month, dia.day, int.parse(p[0]), int.parse(p[1]));
    return quando.isAfter(agora);
  }

  //horarios ('HH:mm') livres de um monitor numa data
  static Future<List<String>> _livres(
    String monitorId,
    Map<String, dynamic> monitor,
    DateTime data,
  ) async {
    final dias = List<int>.from(monitor['dias'] ?? []);
    if (!dias.contains(data.weekday)) return [];

    final todos = List<String>.from(monitor['horarios'] ?? []);
    final ocupados = await bd
        .collection('ocupados')
        .where('monitor_id', isEqualTo: monitorId)
        .where('data', isEqualTo: dataParaBanco(data))
        .get();
    final usados = {for (final o in ocupados.docs) o.data()['horario'] as String};

    final agora = DateTime.now();
    final livres = [
      for (final h in todos)
        if (!usados.contains(h) && _futuro(data, h, agora)) h,
    ];
    livres.sort();
    return livres;
  }

  //monitores da disciplina com horario livre no dia: id, nome, foto_url
  static Future<List<Map<String, dynamic>>> monitoresDisponiveis(
    String disciplinaId,
    DateTime data,
  ) async {
    final q = await bd
        .collection('monitores')
        .where('disciplina_ids', arrayContains: disciplinaId)
        .get();

    final lista = <Map<String, dynamic>>[];
    for (final doc in q.docs) {
      if (doc.id == uidAtual) continue;
      final livres = await _livres(doc.id, doc.data(), data);
      if (livres.isNotEmpty) {
        lista.add({
          'id': doc.id,
          'nome': doc.data()['nome'] as String,
          'foto_url': doc.data()['foto_url'],
        });
      }
    }
    lista.sort((a, b) => (a['nome'] as String).compareTo(b['nome'] as String));
    return lista;
  }

  //horarios livres ja formatados ('8:00')
  static Future<List<String>> horarios(String monitorId, DateTime data) async {
    final doc = await bd.collection('monitores').doc(monitorId).get();
    final dados = doc.data();
    if (dados == null) return [];
    final livres = await _livres(monitorId, dados, data);
    return [for (final h in livres) horaParaTela(h)];
  }

  //cria o agendamento de forma atomica; devolve o id.
  //o documento em "ocupados" tem id fixo (monitor+data+hora), entao dois alunos
  //nunca conseguem o mesmo horario
  static Future<String> agendar({
    required String monitorId,
    required String disciplinaId,
    required DateTime data,
    required String horario,
    String? observacao,
  }) async {
    final hora = horaParaBanco(horario);
    final dataStr = dataParaBanco(data);

    if (monitorId == uidAtual) {
      throw const ErroApp('Você não pode agendar com você mesmo');
    }
    if (!_futuro(data, hora, DateTime.now())) {
      throw const ErroApp('Esse horário já passou');
    }

    final ocupadoId = '${monitorId}_${dataStr}_${hora.replaceAll(':', '')}';
    final agRef = bd.collection('agendamentos').doc();

    try {
      await bd.runTransaction((tx) async {
        final ocupadoRef = bd.collection('ocupados').doc(ocupadoId);
        final ocupado = await tx.get(ocupadoRef);
        final monitor = await tx.get(bd.collection('monitores').doc(monitorId));
        final disciplina = await tx.get(bd.collection('disciplinas').doc(disciplinaId));
        final aluno = await tx.get(bd.collection('perfis').doc(uidAtual));

        if (ocupado.exists) throw const ErroApp('Horário indisponível');

        final m = monitor.data();
        if (m == null) throw const ErroApp('Monitor não encontrado');
        if (!List<String>.from(m['disciplina_ids'] ?? []).contains(disciplinaId)) {
          throw const ErroApp('Esse monitor não ensina essa disciplina');
        }
        if (!List<int>.from(m['dias'] ?? []).contains(data.weekday) ||
            !List<String>.from(m['horarios'] ?? []).contains(hora)) {
          throw const ErroApp('Horário fora da disponibilidade do monitor');
        }

        tx.set(ocupadoRef, {
          'monitor_id': monitorId,
          'data': dataStr,
          'horario': hora,
          'agendamento_id': agRef.id,
        });
        tx.set(agRef, {
          'aluno_id': uidAtual,
          'monitor_id': monitorId,
          'disciplina_id': disciplinaId,
          'aluno_nome': (aluno.data()?['nome'] as String?) ?? '',
          'monitor_nome': (m['nome'] as String?) ?? '',
          'disciplina_nome': (disciplina.data()?['nome'] as String?) ?? '',
          'data': dataStr,
          'horario': hora,
          'observacao': (observacao == null || observacao.isEmpty) ? null : observacao,
          'status': 'agendado',
          'ocupado_id': ocupadoId,
          'criado_em': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'already-exists') {
        throw const ErroApp('Horário indisponível');
      }
      rethrow;
    }
    return agRef.id;
  }

  //cancela (aluno ou monitor) e libera o horario
  static Future<void> cancelar(String id) async {
    final ref = bd.collection('agendamentos').doc(id);
    await bd.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final d = snap.data();
      if (d == null || d['status'] != 'agendado') {
        throw const ErroApp('Agendamento não encontrado');
      }
      if (d['aluno_id'] != uidAtual && d['monitor_id'] != uidAtual) {
        throw const ErroApp('Você não pode cancelar este agendamento');
      }
      tx.update(ref, {'status': 'cancelado'});
      tx.delete(bd.collection('ocupados').doc(d['ocupado_id'] as String));
    });
  }

  static Map<String, dynamic> _linha(String id, Map<String, dynamic> d, String papel) {
    return {
      'id': id,
      'papel': papel,
      'outra_pessoa': papel == 'aluno' ? d['monitor_nome'] : d['aluno_nome'],
      'disciplina': d['disciplina_nome'],
      'data': d['data'],
      'horario': d['horario'],
      'status': d['status'],
      'observacao': d['observacao'],
    };
  }

  //id, papel ('aluno' ou 'monitor'), outra_pessoa, disciplina, data, horario, status, observacao
  static Future<List<Map<String, dynamic>>> meus() async {
    final comoAluno = await bd
        .collection('agendamentos')
        .where('aluno_id', isEqualTo: uidAtual)
        .get();
    final comoMonitor = await bd
        .collection('agendamentos')
        .where('monitor_id', isEqualTo: uidAtual)
        .get();

    final r = <Map<String, dynamic>>[
      for (final d in comoAluno.docs) _linha(d.id, d.data(), 'aluno'),
      for (final d in comoMonitor.docs) _linha(d.id, d.data(), 'monitor'),
    ];
    //mais recentes primeiro
    r.sort((x, y) => '${y['data']} ${y['horario']}'.compareTo('${x['data']} ${x['horario']}'));
    return r;
  }
}
