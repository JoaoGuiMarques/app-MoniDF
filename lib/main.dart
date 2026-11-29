import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart'; //gerado pelo comando: flutterfire configure
import 'servicos/servicoAuth.dart';
import 'telaInicial.dart';
import 'telaHome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MoniDFApp());
}

class MoniDFApp extends StatelessWidget {
  const MoniDFApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoniDF',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: GoogleFonts.poppins().fontFamily,
        scaffoldBackgroundColor: Colors.white,
      ),
      //sessao salva: quem ja entrou vai direto para a home
      home: ServicoAuth.logado ? const TelaHome() : const TelaInicial(),
    );
  }
}
