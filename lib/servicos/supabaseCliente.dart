import 'package:supabase_flutter/supabase_flutter.dart';

//atalho para o cliente do Supabase (so use depois do Supabase.initialize no main)
final SupabaseClient supabase = Supabase.instance.client;

//id do usuario logado
String get uidAtual => supabase.auth.currentUser!.id;
