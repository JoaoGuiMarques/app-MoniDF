import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'rodape.dart';
import 'servicos/repositorioHome.dart';

class TelaHome extends StatefulWidget {
  const TelaHome({super.key});

  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  int _paginaNoticia = 0;

  List<Map<String, dynamic>> _noticias = [];
  List<Map<String, dynamic>> _monitoresFav = [];
  List<Map<String, dynamic>> _disciplinasFav = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final n = await RepositorioHome.noticias();
      final m = await RepositorioHome.monitoresFavoritos();
      final d = await RepositorioHome.disciplinasFavoritas();
      if (!mounted) return;
      setState(() {
        _noticias = n;
        _monitoresFav = m;
        _disciplinasFav = d;
      });
    } catch (_) {
      //mantem a tela vazia se falhar (sem internet, por exemplo)
    }
  }

  //secao com titulo grande
  Widget _titulo(String texto) {
    return Text(
      texto,
      style: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textoEscuro,
      ),
    );
  }

  Widget _subtitulo(String texto) {
    return Text(
      texto,
      style: GoogleFonts.poppins(fontSize: 20, color: Colors.black),
    );
  }

  Widget _chipDisciplina(String texto) {
    return GestureDetector(
      onTap: () {
        // TODO: abrir monitores desta area
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
        decoration: BoxDecoration(
          color: azulPrincipal,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          texto,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const divisor = Divider(height: 2, thickness: 2, color: Colors.black);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //boas-vindas
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  children: [
                    Text.rich(
                      textAlign: TextAlign.center,
                      TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: textoEscuro,
                          height: 1.3,
                        ),
                        children: const [
                          TextSpan(text: 'Seja bem-vindo\nao '),
                          TextSpan(
                            text: 'MoniDF',
                            style: TextStyle(color: azulPrincipal),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text.rich(
                      textAlign: TextAlign.center,
                      TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          color: textoEscuro,
                          height: 1.4,
                        ),
                        children: const [
                          TextSpan(text: 'A plataforma de\nmonitoria da '),
                          TextSpan(
                            text: 'UnDF',
                            style: TextStyle(color: azulCampo),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              divisor,

              //favoritos
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _titulo('Favoritos'),
                        TextButton(
                          onPressed: () {
                            // TODO: editar favoritos
                          },
                          child: Text(
                            'EDITAR',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: azulPrincipal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _subtitulo('Monitores'),
                    const SizedBox(height: 8),
                    if (_monitoresFav.isEmpty)
                      Text(
                        'Nenhum monitor favoritado',
                        style: GoogleFonts.poppins(fontSize: 14, color: textoEscuro),
                      )
                    else
                      Row(
                        children: [
                          for (final m in _monitoresFav)
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.account_circle_outlined,
                                    size: 56,
                                    color: azulPrincipal,
                                  ),
                                  Text(
                                    m['nome'] as String,
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    _subtitulo('Disciplinas'),
                    const SizedBox(height: 12),
                    if (_disciplinasFav.isEmpty)
                      Text(
                        'Nenhuma disciplina favoritada',
                        style: GoogleFonts.poppins(fontSize: 14, color: textoEscuro),
                      )
                    else
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final d in _disciplinasFav)
                            _chipDisciplina(d['nome'] as String),
                        ],
                      ),
                  ],
                ),
              ),
              divisor,

              //noticias
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titulo('Notícias'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 180,
                      child: _noticias.isEmpty
                          ? Center(
                              child: Text(
                                'Sem notícias por enquanto',
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            )
                          : PageView.builder(
                        itemCount: _noticias.length,
                        onPageChanged: (i) =>
                            setState(() => _paginaNoticia = i),
                        itemBuilder: (_, i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: azulPrincipal),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _noticias[i]['titulo'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: azulPrincipal,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: Text(
                                  (_noticias[i]['texto'] as String?) ?? '',
                                  overflow: TextOverflow.fade,
                                  style: GoogleFonts.poppins(fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    //bolinhas indicadoras
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_noticias.length, (i) {
                        final ativa = i == _paginaNoticia;
                        return Container(
                          width: 14,
                          height: 14,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ativa ? azulPrincipal : Colors.transparent,
                            border: Border.all(color: azulPrincipal),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const Rodape(indiceAtual: 0),
    );
  }
}