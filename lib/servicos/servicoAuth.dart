import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'erros.dart';
import 'firebaseCliente.dart';

class ServicoAuth {
  static bool get logado => autenticacao.currentUser != null;

  //matricula vira id de documento, entao so aceita letras, numeros, _ e -
  static final _formatoMatricula = RegExp(r'^[A-Za-z0-9_-]+$');

  static String _traduzir(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'E-mail inválido';
      case 'user-disabled':
        return 'Esta conta foi desativada';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail/matrícula ou senha incorretos';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado';
      case 'weak-password':
        return 'A senha precisa ter pelo menos 6 caracteres';
      case 'network-request-failed':
        return 'Sem conexão com a internet';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde';
      case 'requires-recent-login':
        return 'Por segurança, saia e entre novamente para fazer isso';
      default:
        return e.message ?? 'Erro de autenticação (${e.code})';
    }
  }

  //cria a conta + perfil + indice de matricula
  static Future<void> cadastrar({
    required String matricula,
    required String email,
    required String senha,
  }) async {
    final mat = matricula.trim();
    final mail = email.trim();
    if (!_formatoMatricula.hasMatch(mat)) {
      throw const ErroApp('Matrícula inválida (use só letras e números)');
    }
    try {
      final existente = await bd.collection('matriculas').doc(mat).get();
      if (existente.exists) {
        throw const ErroApp('Esta matrícula já está cadastrada');
      }

      final cred = await autenticacao.createUserWithEmailAndPassword(
        email: mail,
        password: senha,
      );
      final uid = cred.user!.uid;

      try {
        final lote = bd.batch();
        lote.set(bd.collection('perfis').doc(uid), {
          'nome': mail.split('@').first,
          'email': mail,
          'matricula': mat,
          'telefone': null,
          'foto_url': null,
          'e_monitor': false,
          'criado_em': FieldValue.serverTimestamp(),
          'preferencias': {
            'tema': 'claro',
            'idioma': 'pt',
            'tamanho_fonte': 'padrao',
            'modo_daltonismo': 'nenhum',
          },
        });
        lote.set(bd.collection('matriculas').doc(mat), {
          'email': mail,
          'uid': uid,
        });
        await lote.commit();
      } catch (_) {
        //nao deixa uma conta sem perfil
        await cred.user!.delete();
        rethrow;
      }

      //o fluxo do app manda para o login depois do cadastro
      await autenticacao.signOut();
    } on FirebaseAuthException catch (e) {
      throw ErroApp(_traduzir(e));
    }
  }

  //aceita e-mail ou matricula
  static Future<void> entrar({required String login, required String senha}) async {
    var email = login.trim();
    try {
      if (!email.contains('@')) {
        if (!_formatoMatricula.hasMatch(email)) {
          throw const ErroApp('Matrícula não encontrada');
        }
        final doc = await bd.collection('matriculas').doc(email).get();
        if (!doc.exists) throw const ErroApp('Matrícula não encontrada');
        email = doc.data()!['email'] as String;
      }
      await autenticacao.signInWithEmailAndPassword(email: email, password: senha);
    } on FirebaseAuthException catch (e) {
      throw ErroApp(_traduzir(e));
    }
  }

  static Future<void> sair() => autenticacao.signOut();

  static Future<void> recuperarSenha(String email) async {
    try {
      await autenticacao.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw ErroApp(_traduzir(e));
    }
  }

  static Future<void> trocarSenha(String novaSenha) async {
    try {
      await autenticacao.currentUser!.updatePassword(novaSenha);
    } on FirebaseAuthException catch (e) {
      throw ErroApp(_traduzir(e));
    }
  }

  //apaga os dados do usuario e depois a conta (pede a senha para confirmar)
  static Future<void> excluirConta({required String senhaAtual}) async {
    final user = autenticacao.currentUser!;
    final uid = user.uid;
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: senhaAtual),
      );

      final perfilRef = bd.collection('perfis').doc(uid);
      final perfil = await perfilRef.get();
      final mat = perfil.data()?['matricula'] as String?;

      for (final sub in ['favoritosMonitores', 'favoritosDisciplinas']) {
        final q = await perfilRef.collection(sub).get();
        for (final d in q.docs) {
          await d.reference.delete();
        }
      }
      await bd.collection('monitores').doc(uid).delete();
      if (mat != null) await bd.collection('matriculas').doc(mat).delete();
      await perfilRef.delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw ErroApp(_traduzir(e));
    }
  }
}
