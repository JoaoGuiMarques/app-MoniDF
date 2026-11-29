import 'package:cloud_firestore/cloud_firestore.dart';
import 'erros.dart';
import 'firebaseCliente.dart';

class RepositorioPerfil {
  static DocumentReference<Map<String, dynamic>> get _ref =>
      bd.collection('perfis').doc(uidAtual);

  //nome, email, matricula, telefone, foto_url, e_monitor
  static Future<Map<String, dynamic>> meuPerfil() async {
    final doc = await _ref.get();
    final dados = doc.data();
    if (dados == null) throw const ErroApp('Perfil não encontrado');
    return {...dados, 'id': doc.id};
  }

  static Future<void> atualizar({String? nome, String? telefone, String? fotoUrl}) async {
    final dados = <String, dynamic>{
      if (nome != null) 'nome': nome,
      if (telefone != null) 'telefone': telefone,
      if (fotoUrl != null) 'foto_url': fotoUrl,
    };
    if (dados.isEmpty) return;
    await _ref.update(dados);

    //se for monitor, mantem a copia publica (nome e foto) em dia
    final mon = bd.collection('monitores').doc(uidAtual);
    if ((await mon.get()).exists) {
      await mon.update({
        if (nome != null) 'nome': nome,
        if (fotoUrl != null) 'foto_url': fotoUrl,
      });
    }
  }

  //tema, idioma, tamanho_fonte, modo_daltonismo
  static Future<Map<String, dynamic>> preferencias() async {
    final doc = await _ref.get();
    final p = doc.data()?['preferencias'] as Map<String, dynamic>?;
    return p ??
        {
          'tema': 'claro',
          'idioma': 'pt',
          'tamanho_fonte': 'padrao',
          'modo_daltonismo': 'nenhum',
        };
  }

  static Future<void> salvarPreferencias(Map<String, dynamic> dados) async {
    await _ref.set({'preferencias': dados}, SetOptions(merge: true));
  }
}
