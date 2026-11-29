import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'datas.dart';
import 'telaAgendamentos.dart';
import 'servicos/repositorioAgendamentos.dart';
import 'servicos/erros.dart';

class TelaConfirmacao extends StatefulWidget {
  final String materia;
  final String disciplinaId;
  final String monitorId;
  final String monitor;
  final DateTime data;
  final String horario;

  const TelaConfirmacao({
    super.key,
    required this.materia,
    required this.disciplinaId,
    required this.monitorId,
    required this.monitor,
    required this.data,
    required this.horario,
  });

  @override
  State<TelaConfirmacao> createState() => _TelaConfirmacaoState();
}

class _TelaConfirmacaoState extends State<TelaConfirmacao> {
  final _obsController = TextEditingController();

  @override
  void dispose() {
    _obsController.dispose();
    super.dispose();
  }

  bool _enviando = false;

  Future<void> _confirmar() async {
    setState(() => _enviando = true);
    try {
      await RepositorioAgendamentos.agendar(
        monitorId: widget.monitorId,
        disciplinaId: widget.disciplinaId,
        data: widget.data,
        horario: widget.horario,
        observacao: _obsController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Monitoria agendada!')),
      );
      //vai para Agendamentos e limpa o fluxo de agendar
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TelaAgendamentos()),
        (route) => false,
      );
    } on ErroApp catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dia = widget.data.day.toString().padLeft(2, '0');
    final horaFormatada = widget.horario.replaceAll(':', 'h');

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
                'Monitoria',
                style: GoogleFonts.poppins(
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: textoEscuro,
                ),
              ),
              const SizedBox(height: 16),

              //resumo: monitor, materia, horario e data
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
                          widget.monitor,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: textoEscuro,
                          ),
                        ),
                        Text(
                          widget.materia,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textoEscuro,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    horaFormatada,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textoEscuro,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    children: [
                      Text(
                        dia,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: textoEscuro,
                        ),
                      ),
                      Text(
                        abreviacaoMes(widget.data),
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textoEscuro,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 40),

              //confirmar
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton(
                  onPressed: _enviando ? null : _confirmar,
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

              //cancelar (volta para escolher outro horario)
              SizedBox(
                width: double.infinity,
                height: 64,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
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
              const SizedBox(height: 56),

              //observacao
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline,
                      size: 48, color: azulPrincipal),
                  const SizedBox(width: 16),
                  Text(
                    'Alguma observação?',
                    style: GoogleFonts.poppins(fontSize: 22),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _obsController,
                textAlign: TextAlign.center,
                maxLines: 3,
                minLines: 1,
                style: GoogleFonts.poppins(fontSize: 20),
                decoration: InputDecoration(
                  hintText: 'Observação...',
                  hintStyle:
                      GoogleFonts.poppins(fontSize: 20, color: Colors.black),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 18),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: azulPrincipal, width: 2.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: azulPrincipal, width: 2.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}