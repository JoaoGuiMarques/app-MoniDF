import 'package:material_ui/material_ui.dart';
import 'firebaseCliente.dart';

//traduz a chave de icone do banco para um IconData
IconData iconePorNome(String nome) {
  switch (nome) {
    case 'functions':
      return Icons.functions;
    case 'code':
      return Icons.code;
    case 'chat':
      return Icons.chat_bubble_outline;
    default:
      return Icons.menu_book_outlined;
  }
}

class RepositorioMaterias {
  //areas = valores distintos do campo "area" das disciplinas
  static Future<List<String>> areas() async {
    final disc = await disciplinas();
    final nomes = {for (final d in disc) d['areas']['nome'] as String}.toList();
    nomes.sort();
    return nomes;
  }

  //cada item: id (String), nome, icone, areas: {nome}
  static Future<List<Map<String, dynamic>>> disciplinas() async {
    final r = await bd.collection('disciplinas').get();
    final lista = [
      for (final doc in r.docs)
        {
          'id': doc.id,
          'nome': doc.data()['nome'] as String,
          'icone': (doc.data()['icone'] as String?) ?? 'book',
          'areas': {'nome': (doc.data()['area'] as String?) ?? ''},
        },
    ];
    lista.sort((a, b) => (a['nome'] as String).compareTo(b['nome'] as String));
    return lista;
  }
}
