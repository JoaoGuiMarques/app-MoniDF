import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'telaLogin.dart';
import 'servicos/servicoAuth.dart';
import 'servicos/erros.dart';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final _matriculaController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarController = TextEditingController();
  bool _aceitouTermos = false;
  bool _ocultarSenha = true;
  bool _ocultarConfirmar = true;
  bool _carregando = false;

  @override
  void dispose() {
    _matriculaController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  //olho para mostrar/ocultar senha
  Widget _olho(bool oculto, VoidCallback onTap) {
    return IconButton(
      icon: Icon(
        oculto ? Icons.visibility_off : Icons.visibility,
        color: azulIcone,
      ),
      onPressed: onTap,
    );
  }

  Future<void> _cadastrar() async {
    String? erro;
    if (_matriculaController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _senhaController.text.isEmpty ||
        _confirmarController.text.isEmpty) {
      erro = 'Preencha todos os campos';
    } else if (_senhaController.text.length < 6) {
      erro = 'A senha precisa ter pelo menos 6 caracteres';
    } else if (_senhaController.text != _confirmarController.text) {
      erro = 'As senhas não coincidem';
    } else if (!_aceitouTermos) {
      erro = 'Aceite os termos para continuar';
    }

    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
      return;
    }

    setState(() => _carregando = true);
    try {
      await ServicoAuth.cadastrar(
        matricula: _matriculaController.text,
        email: _emailController.text,
        senha: _senhaController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conta criada! Faça login.')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TelaLogin()),
      );
    } on ErroApp catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 120,
                color: azulPrincipal,
              ),
              const SizedBox(height: 12),
              Text(
                'Cadastre-se',
                style: GoogleFonts.poppins(
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: textoEscuro,
                ),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _matriculaController,
                keyboardType: TextInputType.number,
                decoration: decoracaoCampo('Matrícula', Icons.badge_outlined),
              ),
              const SizedBox(height: 18),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: decoracaoCampo('E-mail', Icons.mail),
              ),
              const SizedBox(height: 18),

              TextField(
                controller: _senhaController,
                obscureText: _ocultarSenha,
                decoration: decoracaoCampo(
                  'Senha',
                  Icons.lock,
                  sufixo: _olho(_ocultarSenha,
                      () => setState(() => _ocultarSenha = !_ocultarSenha)),
                ),
              ),
              const SizedBox(height: 18),

              TextField(
                controller: _confirmarController,
                obscureText: _ocultarConfirmar,
                decoration: decoracaoCampo(
                  'Confirmar senha',
                  Icons.lock,
                  sufixo: _olho(
                      _ocultarConfirmar,
                      () => setState(
                          () => _ocultarConfirmar = !_ocultarConfirmar)),
                ),
              ),
              const SizedBox(height: 8),

              //termos
              Row(
                children: [
                  Checkbox(
                    value: _aceitouTermos,
                    onChanged: (v) =>
                        setState(() => _aceitouTermos = v ?? false),
                    activeColor: azulPrincipal,
                    side: const BorderSide(color: azulPrincipal, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Text('Termos', style: GoogleFonts.poppins(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton(
                  onPressed: _carregando ? null : _cadastrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azulPrincipal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                  child: Text(
                    'Cadastrar',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              //ja tem conta
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Já possui conta? ',
                      style: GoogleFonts.poppins(fontSize: 16)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const TelaLogin()),
                    ),
                    child: Text(
                      'Login',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}