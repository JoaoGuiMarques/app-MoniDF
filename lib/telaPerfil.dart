import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'rodape.dart';
import 'telaAcessibilidade.dart';
import 'telaInicial.dart';
import 'telaMeusDados.dart';
import 'servicos/servicoAuth.dart';
import 'servicos/repositorioPerfil.dart';

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil> {
  Map<String, dynamic>? _perfil;

  String get nome => (_perfil?['nome'] as String?) ?? '';
  String get email => (_perfil?['email'] as String?) ?? '';
  String? get fotoUrl => _perfil?['foto_url'] as String?;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final p = await RepositorioPerfil.meuPerfil();
      if (mounted) setState(() => _perfil = p);
    } catch (_) {
      //mantem vazio se falhar
    }
  }

  //linha de menu (icone, titulo, subtitulo opcional e seta)
  Widget _item({
    required IconData icone,
    required String titulo,
    String? subtitulo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Row(
          children: [
            Icon(icone, size: 44, color: Colors.black),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: textoEscuro,
                    ),
                  ),
                  if (subtitulo != null)
                    Text(
                      subtitulo,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: textoEscuro,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 40, color: Colors.black),
          ],
        ),
      ),
    );
  }

  //foto do usuario ou icone padrao
  Widget _avatar() {
    if (fotoUrl == null) {
      return const Icon(
        Icons.account_circle_outlined,
        size: 110,
        color: azulPrincipal,
      );
    }
    return CircleAvatar(
      radius: 55,
      backgroundImage: NetworkImage(fotoUrl!),
    );
  }

  @override
  Widget build(BuildContext context) {
    const divisor = Divider(height: 2, thickness: 2, color: Colors.black);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            //cabecalho com avatar, nome e e-mail
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Row(
                children: [
                  _avatar(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nome,
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: textoEscuro,
                          ),
                        ),
                        Text(
                          email,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: textoEscuro,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            divisor,

            _item(
              icone: Icons.person,
              titulo: 'Meus Dados',
              subtitulo: 'Altere as informações',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MeusDadosScreen()),
                ).then((_) => _carregar());
                },
            ),
            divisor,

            //abre a tela de acessibilidade
            _item(
              icone: Icons.accessibility_new,
              titulo: 'Acessibilidade',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TelaAcessibilidade()),
                );
              },
            ),
            divisor,

            _item(
              icone: Icons.description_outlined,
              titulo: 'Termos de uso',
              onTap: () {
                // TODO: tela de termos de uso
              },
            ),

            const Spacer(),

            //botao sair: volta para a tela inicial e limpa o historico
            OutlinedButton(
              onPressed: () async {
                await ServicoAuth.sair();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const TelaInicial()),
                  (route) => false,
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding:
                    const EdgeInsets.symmetric(horizontal: 56, vertical: 22),
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Sair',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: const Rodape(indiceAtual: 4),
    );
  }
}