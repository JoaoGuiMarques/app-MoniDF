import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'servicos/repositorioMonitor.dart';

//confirma a disponibilidade escolhida na tela do monitor
class TelaConfirmacaoMonitor extends StatefulWidget {
  final String nome;
  final List<String> disciplinaIds;
  final List<String> disciplinas;
  final List<String> dias; // 'SEG'...
  final List<String> horarios; // '8h'... (ja em ordem)

  const TelaConfirmacaoMonitor({
    super.key,
    required this.nome,
    required this.disciplinaIds,
    required this.disciplinas,
    required this.dias,
    required this.horarios,
  });

  @override
  State<TelaConfirmacaoMonitor> createState() =>
      _TelaConfirmacaoMonitorState();
}

class _TelaConfirmacaoMonitorState extends State<TelaConfirmacaoMonitor> {
  bool _salvando = false;

  Future<void> _confirmar() async {
    setState(() => _salvando = true);
    try {
      await RepositorioMonitor.salvar(
        disciplinaIds: widget.disciplinaIds,
        dias: widget.dias,
        horarios: widget.horarios,
      );
      if (!mounted) return;
      //volta para a tela do monitor, que mostra o aviso de sucesso
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    }
  }

  int _hora(String h) => int.parse(h.replaceAll('h', ''));

  //etiqueta azul (so exibicao)
  Widget _etiqueta(String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: azulPrincipal,
      child: Text(
        texto,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _titulo(String texto) {
    return Text(
      texto,
      style: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textoEscuro,
      ),
    );
  }

  Widget _grupo(String titulo, List<String> itens) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titulo(titulo),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final i in itens) _etiqueta(i)],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final manha = [for (final h in widget.horarios) if (_hora(h) < 12) h];
    final tarde = [for (final h in widget.horarios) if (_hora(h) >= 12 && _hora(h) < 18) h];
    final noite = [for (final h in widget.horarios) if (_hora(h) >= 18) h];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //marca
              Row(
                children: [
                  const LogoUnDF(largura: 64),
                  const SizedBox(width: 4),
                  Text(
                    'MoniDF',
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: azulPrincipal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'Disponibilidade',
                style: GoogleFonts.poppins(
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: textoEscuro,
                ),
              ),
              const SizedBox(height: 16),

              //quem e o monitor
              Row(
                children: [
                  const Icon(Icons.account_circle_outlined,
                      size: 64, color: azulPrincipal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.nome,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: textoEscuro,
                          ),
                        ),
                        Text(
                          'Monitor',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: textoEscuro,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              //resumo do que foi escolhido
              _grupo('Disciplinas', widget.disciplinas),
              _grupo('Dias', widget.dias),
              _titulo('Horários'),
              const SizedBox(height: 10),
              if (manha.isNotEmpty) _grupoPeriodo('Manhã', manha),
              if (tarde.isNotEmpty) _grupoPeriodo('Tarde', tarde),
              if (noite.isNotEmpty) _grupoPeriodo('Noite', noite),
              const SizedBox(height: 8),

              Text(
                'Os alunos poderão agendar monitorias nesses dias e horários.',
                style: GoogleFonts.poppins(fontSize: 15, color: textoEscuro),
              ),
              const SizedBox(height: 28),

              //confirmar
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton(
                  onPressed: _salvando ? null : _confirmar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azulPrincipal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'CONFIRMAR',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              //cancelar (volta para editar a escolha)
              SizedBox(
                width: double.infinity,
                height: 64,
                child: OutlinedButton(
                  onPressed: _salvando ? null : () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: azulPrincipal,
                    side: const BorderSide(color: azulPrincipal),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'CANCELAR',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //periodo do dia dentro de Horarios
  Widget _grupoPeriodo(String titulo, List<String> horas) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: GoogleFonts.poppins(fontSize: 17, color: textoEscuro),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final h in horas) _etiqueta(h)],
          ),
        ],
      ),
    );
  }
}
