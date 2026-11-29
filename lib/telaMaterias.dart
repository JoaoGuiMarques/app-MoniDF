import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'rodape.dart';
import 'telaAgendar.dart';
import 'servicos/repositorioMaterias.dart';

class Materia {
  final String id;
  final String nome;
  final String area; // EXATAS ou HUMANAS
  final IconData icone;

  const Materia({
    required this.id,
    required this.nome,
    required this.area,
    required this.icone,
  });
}

class TelaMaterias extends StatefulWidget {
  const TelaMaterias({super.key});

  @override
  State<TelaMaterias> createState() => _TelaMateriasState();
}

class _TelaMateriasState extends State<TelaMaterias> {
  final _buscaController = TextEditingController();
  String? _areaSel; // null = todas

  List<Materia> _materias = [];
  List<String> _areas = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final areas = await RepositorioMaterias.areas();
      final disc = await RepositorioMaterias.disciplinas();
      if (!mounted) return;
      setState(() {
        _areas = areas;
        _materias = [
          for (final d in disc)
            Materia(
              id: d['id'] as String,
              nome: d['nome'] as String,
              area: d['areas']['nome'] as String,
              icone: iconePorNome(d['icone'] as String),
            ),
        ];
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar matérias: $e')),
      );
    }
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  //aplica busca por texto e filtro por area
  List<Materia> get _filtradas {
    final busca = _buscaController.text.trim().toUpperCase();
    return _materias.where((m) {
      final okArea = _areaSel == null || m.area == _areaSel;
      final okBusca = busca.isEmpty || m.nome.contains(busca);
      return okArea && okBusca;
    }).toList();
  }

  Widget _chipArea(String area) {
    final sel = _areaSel == area;
    return GestureDetector(
      //toca de novo para desmarcar
      onTap: () => setState(() => _areaSel = sel ? null : area),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
        decoration: BoxDecoration(
          color: sel ? Colors.white : azulPrincipal,
          border: Border.all(color: azulPrincipal, width: 2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          area,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: sel ? azulPrincipal : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _linhaMateria(Materia m) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: azulCampo,
            child: Icon(m.icone, size: 34, color: Colors.black),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              m.nome,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: textoEscuro,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TelaAgendar(materia: m)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: azulPrincipal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            child: Text(
              'AGENDAR',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const divisor = Divider(height: 2, thickness: 2, color: Colors.black);
    final lista = _filtradas;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            //titulo
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Matérias',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: textoEscuro,
                  ),
                ),
              ),
            ),

            //busca
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: TextField(
                controller: _buscaController,
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.poppins(fontSize: 18),
                decoration: InputDecoration(
                  hintText: 'Pesquisar matéria...',
                  hintStyle:
                      GoogleFonts.poppins(fontSize: 18, color: Colors.black),
                  prefixIcon: const Icon(Icons.search,
                      size: 32, color: textoEscuro),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: azulPrincipal, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: azulPrincipal, width: 2),
                  ),
                ),
              ),
            ),

            //areas
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 24, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ÁREAS',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textoEscuro,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final a in _areas) ...[
                    _chipArea(a),
                    const SizedBox(width: 16),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            //lista
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : lista.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhuma matéria encontrada',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    )
                  : ListView.separated(
                      itemCount: lista.length,
                      separatorBuilder: (_, _) => divisor,
                      itemBuilder: (_, i) => _linhaMateria(lista[i]),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const Rodape(indiceAtual: 1),
    );
  }
}