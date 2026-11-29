import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'rodape.dart';
import 'telaConfirmacaoMonitor.dart';
import 'servicos/repositorioMaterias.dart';
import 'servicos/repositorioMonitor.dart';
import 'servicos/repositorioPerfil.dart';

class TelaMonitor extends StatefulWidget {
  const TelaMonitor({super.key});

  @override
  State<TelaMonitor> createState() => _TelaMonitorState();
}

class _TelaMonitorState extends State<TelaMonitor> {
  //atributos
  String _nome = '';
  bool _carregando = true;
  List<Map<String, dynamic>> _disciplinasBanco = []; // id + nome
  final Set<String> _disciplinasSel = {};
  final Set<String> _diasSel = {};
  final Set<String> _horariosSel = {};

  //opcoes de cada secao
  static const List<String> _dias = ['SEG', 'TER', 'QUA', 'QUI', 'SEX'];
  static const List<String> _manha = ['8h', '9h', '10h', '11h'];
  static const List<String> _tarde = ['13h', '14h', '15h', '16h'];
  static const List<String> _noite = ['18h', '19h', '20h', '21h'];

  List<String> get _disciplinas => [
        for (final d in _disciplinasBanco) d['nome'] as String,
      ];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  //carrega nome, disciplinas e o que o monitor ja tinha salvo
  Future<void> _carregar() async {
    try {
      final perfil = await RepositorioPerfil.meuPerfil();
      final disc = await RepositorioMaterias.disciplinas();
      final atual = await RepositorioMonitor.atual();
      if (!mounted) return;
      setState(() {
        _nome = (perfil['nome'] as String?) ?? '';
        _disciplinasBanco = disc;
        _disciplinasSel
          ..clear()
          ..addAll([
            for (final d in disc)
              if (atual.disciplinaIds.contains(d['id'])) d['nome'] as String,
          ]);
        _diasSel
          ..clear()
          ..addAll(atual.dias);
        _horariosSel
          ..clear()
          ..addAll(atual.horarios);
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      _aviso('Erro ao carregar: $e');
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  int _horaNumero(String h) => int.parse(h.replaceAll('h', ''));

  //valida e abre a tela de confirmacao
  Future<void> _continuar() async {
    if (_disciplinasSel.isEmpty) {
      _aviso('Escolha ao menos uma disciplina');
      return;
    }
    if (_diasSel.isEmpty) {
      _aviso('Escolha ao menos um dia');
      return;
    }
    if (_horariosSel.isEmpty) {
      _aviso('Escolha ao menos um horário');
      return;
    }

    //mantem a ordem das telas (disciplinas do banco, dias da semana, horas crescentes)
    final disciplinas = [
      for (final d in _disciplinasBanco)
        if (_disciplinasSel.contains(d['nome'])) d,
    ];
    final dias = [
      for (final d in _dias)
        if (_diasSel.contains(d)) d,
    ];
    final horarios = _horariosSel.toList()
      ..sort((a, b) => _horaNumero(a).compareTo(_horaNumero(b)));

    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TelaConfirmacaoMonitor(
          nome: _nome,
          disciplinaIds: [for (final d in disciplinas) d['id'] as String],
          disciplinas: [for (final d in disciplinas) d['nome'] as String],
          dias: dias,
          horarios: horarios,
        ),
      ),
    );
    if (!mounted) return;
    if (salvou == true) _aviso('Disponibilidade salva!');
  }

  //marca ou desmarca uma opcao (remove devolve false se nao existia)
  void _alternar(Set<String> conjunto, String valor) {
    setState(() {
      if (!conjunto.remove(valor)) conjunto.add(valor);
    });
  }

  //botao retangular azul (fica invertido quando selecionado)
  Widget _chip({
    required String texto,
    required bool selecionado,
    required VoidCallback onTap,
    double? largura,
    double altura = 34,
    double fonte = 15,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: largura,
        height: altura,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selecionado ? Colors.white : azulPrincipal,
          border: Border.all(color: azulPrincipal, width: 2),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(
          texto,
          style: GoogleFonts.poppins(
            fontSize: fonte,
            fontWeight: FontWeight.w700,
            color: selecionado ? azulPrincipal : Colors.white,
          ),
        ),
      ),
    );
  }

  //secao com titulo grande e conteudo embaixo
  Widget _secao({required String titulo, required Widget conteudo}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 12),
          conteudo,
        ],
      ),
    );
  }

  //coluna de um periodo (titulo + grade 2x2 de horarios)
  Widget _colunaHorario(String titulo, List<String> horas) {
    return Column(
      children: [
        Text(
          titulo,
          style: GoogleFonts.poppins(fontSize: 18, color: textoEscuro),
        ),
        const SizedBox(height: 10),
        //largura = 2 chips (44) + espaco entre eles (6)
        SizedBox(
          width: 94,
          child: Wrap(
            spacing: 6,
            runSpacing: 12,
            children: [
              for (final h in horas)
                _chip(
                  texto: h,
                  selecionado: _horariosSel.contains(h),
                  onTap: () => _alternar(_horariosSel, h),
                  largura: 44,
                  altura: 30,
                  fonte: 14,
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const divisor = Divider(height: 2, thickness: 2, color: Colors.black);

    return Scaffold(
      body: SafeArea(
        child: _carregando
            ? const Center(child: CircularProgressIndicator())
            //scroll evita overflow em telas menores
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    //cabecalho com saudacao
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                color: textoEscuro,
                              ),
                              children: [
                                const TextSpan(text: 'Olá, '),
                                TextSpan(
                                  text: _nome,
                                  style: const TextStyle(color: azulPrincipal),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Escolha as disciplinas, dias e horários que deseja ensinar!',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: textoEscuro,
                            ),
                          ),
                        ],
                      ),
                    ),
                    divisor,

                    //disciplinas
                    _secao(
                      titulo: 'Disciplinas',
                      conteudo: Wrap(
                        spacing: 8,
                        runSpacing: 14,
                        children: [
                          for (final d in _disciplinas)
                            _chip(
                              texto: d,
                              selecionado: _disciplinasSel.contains(d),
                              onTap: () => _alternar(_disciplinasSel, d),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                            ),
                        ],
                      ),
                    ),
                    divisor,

                    //dias
                    _secao(
                      titulo: 'Dias',
                      conteudo: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 14,
                          children: [
                            for (final d in _dias)
                              _chip(
                                texto: d,
                                selecionado: _diasSel.contains(d),
                                onTap: () => _alternar(_diasSel, d),
                                largura: 66,
                                altura: 30,
                              ),
                          ],
                        ),
                      ),
                    ),
                    divisor,

                    //horarios
                    _secao(
                      titulo: 'Horários',
                      conteudo: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _colunaHorario('Manhã', _manha),
                          _colunaHorario('Tarde', _tarde),
                          _colunaHorario('Noite', _noite),
                        ],
                      ),
                    ),

                    //continuar para a confirmacao
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _continuar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: azulPrincipal,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'CONTINUAR',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: const Rodape(indiceAtual: 2),
    );
  }
}
