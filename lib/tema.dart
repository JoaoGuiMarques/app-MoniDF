import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

//cores
const Color azulPrincipal = Color(0xFF1B4594);
const Color azulMedio = Color(0xFF3F7FCB);
const Color azulClaro = Color(0xFF86BFEF);
const Color textoEscuro = Color(0xFF2B2B2B);
const Color azulCampo = Color(0xFF8FCBFF);
const Color azulIcone = Color(0xFF4F7FB0);


//logo desenhado com losangos (troque por Image.asset quando tiver o arquivo oficial)
class LogoUnDF extends StatelessWidget {
  final double largura;

  const LogoUnDF({super.key, this.largura = 220});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: largura,
      fit: BoxFit.contain,
    );
  }
}

InputDecoration decoracaoCampo(String hint, IconData icone, {Widget? sufixo}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.poppins(fontSize: 17, color: Colors.black54),
    prefixIcon: Padding(
      padding: const EdgeInsets.only(left: 16, right: 10),
      child: Icon(icone, size: 30, color: azulIcone),
    ),
    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    suffixIcon: sufixo,
    filled: true,
    fillColor: azulCampo,
    contentPadding: const EdgeInsets.symmetric(vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide.none,
    ),
  );
}

