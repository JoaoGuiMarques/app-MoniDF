import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'rodape.dart';
import 'servicos/repositorioAgendamentos.dart';
import 'servicos/formatos.dart';

//dados de um agendamento
class Agendamento {
  final String? id;
  final bool cancelavel; // futuro e ainda ativo
  final String pessoa; // monitor (visao do aluno) ou aluno (visao do monitor)
  final String disciplina;
  final String dia;
  final String horario;

  const Agendamento({
    this.id,
    this.cancelavel = false,
    required this.pessoa,
    required this.disciplina,
    required this.dia,
    required this.horario,
  });
}

class TelaAgendamentos extends StatefulWidget {
  const TelaAgendamentos({super.key});

  @override
  State<TelaAgendamentos> createState() => _TelaAgendamentosState();
}

class _TelaAgendamentosState extends State<TelaAgendamentos> {
  List<Agendamento> _comoAluno = [];
  List<Agendamento> _comoMonitor = [];
  List<Agendamento> _historico = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final todos = await RepositorioAgendamentos.meus();
      final agora = DateTime.now();
      final a = <Agendamento>[];
      final m = <Agendamento>[];
      final h = <Agendamento>[];

      for (final r in todos) {
        final data = dataDoBanco(r['data'] as String);
        final hora = horaParaTela(r['horario'] as String);
        final p = hora.split(':');
        final quando = DateTime(
          data.year,
          data.month,
          data.day,
          int.parse(p[0]),
          int.parse(p[1]),
        );
        final ativo = r['status'] == 'agendado' && quando.isAfter(agora);
        final item = Agendamento(
          id: r['id'] as String,
          cancelavel: ativo,
          pessoa: r['outra_pessoa'] as String,
          disciplina: r['disciplina'] as String,
          dia:
              '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}',
          horario: hora,
        );
        if (!ativo) {
          h.add(item);
        } else if (r['papel'] == 'aluno') {
          a.add(item);
        } else {
          m.add(item);
        }
      }
      if (!mounted) return;
      setState(() {
        _comoAluno = a.reversed.toList(); //mais proximos primeiro
        _comoMonitor = m.reversed.toList();
        _historico = h;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar agendamentos: $e')),
      );
    }
  }

  Future<void> _cancelar(Agendamento ag) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar monitoria?'),
        content: Text('${ag.disciplina} com ${ag.pessoa}, ${ag.dia} às ${ag.horario}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar monitoria'),
          ),
        ],
      ),
    );
    if (ok != true || ag.id == null) return;
    try {
      await RepositorioAgendamentos.cancelar(ag.id!);
      await _carregar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao cancelar: $e')),
      );
    }
  }

  //botao de filtro
  Widget _filtro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // TODO: abrir opcoes de filtro
        },
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: azulPrincipal, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.filter_alt_outlined,
                  size: 32, color: textoEscuro),
              const SizedBox(width: 12),
              Text(
                'Filtrar',
                style: GoogleFonts.poppins(fontSize: 20, color: textoEscuro),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //secao com titulo e lista horizontal de cards
  Widget _secao(String titulo, List<Agendamento> itens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 2, thickness: 2, color: Colors.black),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Text(
            titulo,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: textoEscuro,
            ),
          ),
        ),
        if (itens.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              'Nenhum agendamento',
              style: GoogleFonts.poppins(fontSize: 16, color: textoEscuro),
            ),
          )
        else
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: itens.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _CardAgendamento(
                agendamento: itens[i],
                onTap: itens[i].cancelavel ? () => _cancelar(itens[i]) : null,
              ),
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  'Agendamentos',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: textoEscuro,
                  ),
                ),
              ),
            ),
            _filtro(),

            //as tres secoes rolam juntas
            Expanded(
              child: _carregando
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _carregar,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _secao('Aluno', _comoAluno),
                    _secao('Monitor', _comoMonitor),
                    _secao('Histórico', _historico),
                  ],
                ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const Rodape(indiceAtual: 3),
    );
  }
}

//card azul de um agendamento
class _CardAgendamento extends StatelessWidget {
  final Agendamento agendamento;
  final VoidCallback? onTap;

  const _CardAgendamento({required this.agendamento, this.onTap});

  @override
  Widget build(BuildContext context) {
    final estilo = GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      height: 1.4,
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      color: azulPrincipal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(agendamento.pessoa, style: estilo),
          Text(agendamento.disciplina, style: estilo),
          Text(agendamento.dia, style: estilo),
          Text(agendamento.horario, style: estilo),
        ],
      ),
      ),
    );
  }
}