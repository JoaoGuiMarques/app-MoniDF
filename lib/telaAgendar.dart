import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'datas.dart';
import 'telaMaterias.dart';
import 'telaConfirmacao.dart';

class TelaAgendar extends StatefulWidget {
  final Materia materia;

  const TelaAgendar({super.key, required this.materia});

  @override
  State<TelaAgendar> createState() => _TelaAgendarState();
}

class _TelaAgendarState extends State<TelaAgendar> {
  late DateTime _inicioSemana; // primeiro dia da faixa de 7 dias
  late DateTime _diaSel;
  String? _monitorSel;

  //TODO: trocar pelos monitores e horarios reais (dependem da materia, do dia e do monitor)
  static const List<String> _monitores = [
    'Pedro', 'João', 'Kauã', 'Maria', 'Paulo',
  ];
  static const List<String> _manha = ['8:00', '8:45', '9:30', '10:15', '11:00'];
  static const List<String> _tarde = ['16:00', '16:45'];
  static const List<String> _noite = ['18:00', '18:45', '19:30', '20:15'];

  @override
  void initState() {
    super.initState();
    final agora = DateTime.now();
    _inicioSemana = DateTime(agora.year, agora.month, agora.day);
    _diaSel = _inicioSemana;
  }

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
  }

  void _escolherHorario(String horario) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TelaConfirmacao(
          materia: widget.materia.nome,
          monitor: _monitorSel!,
          data: _diaSel,
          horario: horario,
        ),
      ),
    );
  }

  Widget _dia(DateTime d) {
    final sel = d == _diaSel;
    return GestureDetector(
      onTap: () => setState(() => _diaSel = d),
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

  Widget _monitor(String nome) {
    final sel = nome == _monitorSel;
    return GestureDetector(
      onTap: () => setState(() => _monitorSel = nome),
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
          _periodo('Manhã', _manha),
          _periodo('Tarde', _tarde),
          _periodo('Noite', _noite),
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final m in _monitores) _monitor(m)],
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