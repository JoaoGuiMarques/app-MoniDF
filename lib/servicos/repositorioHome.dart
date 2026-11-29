import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebaseCliente.dart';

class RepositorioHome {
  static CollectionReference<Map<String, dynamic>> _sub(String nome) =>
      bd.collection('perfis').doc(uidAtual).collection(nome);

  //titulo, texto (as mais recentes primeiro)
  static Future<List<Map<String, dynamic>>> noticias() async {
    final r = await bd.collection('noticias').limit(20).get();
    final lista = [
      for (final d in r.docs)
        if (d.data()['publicada'] != false) d.data(),
    ];
    int tempo(Map<String, dynamic> n) {
      final t = n['criado_em'];
      return t is Timestamp ? t.millisecondsSinceEpoch : 0;
    }

    lista.sort((a, b) => tempo(b).compareTo(tempo(a)));
    return lista.take(5).toList();
  }

  //monitores favoritos: id, nome, foto_url
  static Future<List<Map<String, dynamic>>> monitoresFavoritos() async {
    final favs = await _sub('favoritosMonitores').get();
    final lista = <Map<String, dynamic>>[];
    for (final f in favs.docs) {
      final m = await bd.collection('monitores').doc(f.id).get();
      final d = m.data();
      if (d != null) {
        lista.add({'id': m.id, 'nome': d['nome'], 'foto_url': d['foto_url']});
      }
    }
    return lista;
  }

  //disciplinas favoritas: id, nome
  static Future<List<Map<String, dynamic>>> disciplinasFavoritas() async {
    final favs = await _sub('favoritosDisciplinas').get();
    final lista = <Map<String, dynamic>>[];
    for (final f in favs.docs) {
      final disc = await bd.collection('disciplinas').doc(f.id).get();
      final d = disc.data();
      if (d != null) lista.add({'id': disc.id, 'nome': d['nome']});
    }
    return lista;
  }

  static Future<void> favoritarMonitor(String monitorId) async {
    await _sub('favoritosMonitores').doc(monitorId).set({'criado_em': FieldValue.serverTimestamp()});
  }

  static Future<void> desfavoritarMonitor(String monitorId) async {
    await _sub('favoritosMonitores').doc(monitorId).delete();
  }

  static Future<void> favoritarDisciplina(String disciplinaId) async {
    await _sub('favoritosDisciplinas').doc(disciplinaId).set({'criado_em': FieldValue.serverTimestamp()});
  }

  static Future<void> desfavoritarDisciplina(String disciplinaId) async {
    await _sub('favoritosDisciplinas').doc(disciplinaId).delete();
  }
}
