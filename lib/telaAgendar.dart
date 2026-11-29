import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'datas.dart';
import 'telaMaterias.dart';
import 'telaConfirmacao.dart';
import 'servicos/repositorioAgendamentos.dart';

class TelaAgendar extends StatefulWidget {
  final Materia materia;

  const TelaAgendar({super.key, required this.materia});

  @override
  State<TelaAgendar> createState() => _TelaAgendarState();
}

class _TelaAgendarState extends State<TelaAgendar> {
  late DateTime _inicioSemana; // primeiro dia da faixa de 7 dias
  late DateTime _diaSel;
  Map<String, dynamic>? _monitorSel; // monitor inteiro (id, nome, foto_url)
  List<Map<String, dynamic>> _monitores = [];
  List<String> _horarios = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    final agora = DateTime.now();
    _inicioSemana = DateTime(agora.year, agora.month, agora.day);
    _diaSel = _inicioSemana;
    _carregarMonitores();
  }

  void _erro(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erro: $e')),
    );
  }

  //monitores da materia com horario livre no dia escolhido
  Future<void> _carregarMonitores() async {
    setState(() {
      _carregando = true;
      _monitorSel = null;
      _horarios = [];
    });
    try {
      final lista = await RepositorioAgendamentos.monitoresDisponiveis(
        widget.materia.id,
        _diaSel,
      );
      if (!mounted) return;
      setState(() {
        _monitores = lista;
        _carregando = false;
      });
    } catch (e) {
      if (mounted) setState(() => _carregando = false);
      _erro(e);
    }
  }

  Future<void> _selecionarMonitor(Map<String, dynamic> m) async {
    setState(() {
      _monitorSel = m;
      _horarios = [];
    });
    try {
      final h = await RepositorioAgendamentos.horarios(m['id'] as String, _diaSel);
      if (mounted) setState(() => _horarios = h);
    } catch (e) {
      _erro(e);
    }
  }

  int _hora(String h) => int.parse(h.split(':')[0]);

  List<String> _doPeriodo(int inicio, int fim) =>
      [for (final h in _horarios) if (_hora(h) >= inicio && _hora(h) < fim) h];

  //abre o calendario e reposiciona a faixa de dias
  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _diaSel,
      firstDate: DateTime(hoje.year, hoje.month, hoje.day),
      lastDate: DateTime(hoje.year + 1, hoje.month, hoje.day),
    );
    if (escolhida == null) return;
    setState(() {
      _inicioSemana = escolhida;
      _diaSel = escolhida;
    });
    _carregarMonitores();
  }

  void _escolherHorario(String horario) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TelaConfirmacao(
          materia: widget.materia.nome,
          disciplinaId: widget.materia.id,
          monitorId: _monitorSel!['id'] as String,
          monitor: _monitorSel!['nome'] as String,
          data: _diaSel,
          horario: horario,
        ),
      ),
    );
  }

  Widget _dia(DateTime d) {
    final sel = d == _diaSel;
    return GestureDetector(
      onTap: () {
        setState(() => _diaSel = d);
        _carregarMonitores();
      },
      child: Column(
        children: [
          Text(
            abreviacaoDia(d),
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: sel ? azulPrincipal : Colors.transparent,
            ),
            child: Text(
              '${d.day}',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: sel ? Colors.white : textoEscuro,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monitor(Map<String, dynamic> m) {
    final nome = m['nome'] as String;
    final sel = _monitorSel != null && _monitorSel!['id'] == m['id'];
    return GestureDetector(
      onTap: () => _selecionarMonitor(m),
      child: Column(
        children: [
          const Icon(Icons.account_circle_outlined,
              size: 56, color: azulPrincipal),
          Text(
            nome,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: sel ? azulPrincipal : textoEscuro,
            ),
          ),
        ],
      ),
    );
  }

  Widget _botaoHorario(String h) {
    return GestureDetector(
      onTap: () => _escolherHorario(h),
      child: Container(
        width: 108,
        height: 40,
        alignment: Alignment.center,
        color: azulPrincipal,
        child: Text(
          h,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _periodo(String titulo, List<String> horarios) {
    if (horarios.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [for (final h in horarios) _botaoHorario(h)],
          ),
        ],
      ),
    );
  }

  //area de baixo: aviso ou horarios disponiveis
  Widget _conteudoInferior() {
    if (_carregando) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_monitores.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Nenhum monitor disponível neste dia. Tente outra data.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 18, color: textoEscuro),
        ),
      );
    }
    if (_monitorSel == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: azulPrincipal,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              const Icon(Icons.access_time, size: 64, color: Colors.black),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Escolha um monitor para agendar o horário',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Horários disponíveis',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 12),
          if (_horarios.isEmpty)
            Text(
              'Sem horários livres para este monitor.',
              style: GoogleFonts.poppins(fontSize: 16, color: textoEscuro),
            ),
          _periodo('Manhã', _doPeriodo(0, 12)),
          _periodo('Tarde', _doPeriodo(12, 18)),
          _periodo('Noite', _doPeriodo(18, 24)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dias = List.generate(
      7,
      (i) => DateTime(
        _inicioSemana.year,
        _inicioSemana.month,
        _inicioSemana.day + i,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            //cabecalho: voltar, mes/ano, calendario
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        size: 30, color: textoEscuro),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      '${nomeMes(_diaSel)} ${_diaSel.year}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: textoEscuro,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today_outlined,
                        size: 30, color: textoEscuro),
                    onPressed: _escolherData,
                  ),
                ],
              ),
            ),

            //dias
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final d in dias) _dia(d)],
              ),
            ),
            const SizedBox(height: 16),

            //monitores
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Selecione o monitor',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: textoEscuro,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final m in _monitores)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: _monitor(m),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 2, thickness: 2, color: Colors.black),

            Expanded(child: SingleChildScrollView(child: _conteudoInferior())),
          ],
        ),
      ),
    );
  }
}