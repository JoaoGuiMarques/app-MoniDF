import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

//atalhos (so use depois do Firebase.initializeApp no main)
final FirebaseFirestore bd = FirebaseFirestore.instance;
final FirebaseAuth autenticacao = FirebaseAuth.instance;

//id do usuario logado
String get uidAtual => autenticacao.currentUser!.uid;
