import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tema.dart';
import 'telaHome.dart';
import 'telaEsqueceuSenha.dart';
import 'telaCadastro.dart';
import 'servicos/servicoAuth.dart';
import 'servicos/erros.dart';



class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  //atributos
  final _loginController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _lembrar = false;
  bool _ocultarSenha = true;
  bool _carregando = false;

  //liberar memoria
  @override
  void dispose() {
    _loginController.dispose();
    _senhaController.dispose();
    super.dispose();
  }


  //valida e entra com e-mail ou matricula
  Future<void> _entrar() async {
    if (_loginController.text.trim().isEmpty || _senhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha e-mail/matrícula e senha')),
      );
      return;
    }
    setState(() => _carregando = true);
    try {
      await ServicoAuth.entrar(
        login: _loginController.text,
        senha: _senhaController.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TelaHome()),
        (route) => false,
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

  //estilo dos campos (o mesmo pros dois)
  InputDecoration _decoracao(String hint, IconData icone, {Widget? sufixo}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(fontSize: 17, color: Colors.black54),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 16, right: 10),
        child: Icon(icone, size: 30, color: azulIcone),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIcon: sufixo,
      filled: true,
      fillColor: azulCampo,
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        //scroll evita overflow quando o teclado abre
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            children: [
              //logo
              const LogoUnDF(),
              const SizedBox(height: 20),

              //titulo
              Text(
                'MoniDF',
                style: GoogleFonts.poppins(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: azulPrincipal,
                ),
              ),
              const SizedBox(height: 24),

              //campo email ou matricula
              TextField(
                controller: _loginController,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoracao('E-mail ou Matrícula', Icons.mail),
              ),
              const SizedBox(height: 18),

              //campo senha
              TextField(
                controller: _senhaController,
                obscureText: _ocultarSenha,
                decoration: _decoracao(
                  'Senha',
                  Icons.lock,
                  sufixo: IconButton(
                    icon: Icon(
                      _ocultarSenha ? Icons.visibility_off : Icons.visibility,
                      color: azulIcone,
                    ),
                    onPressed: () =>
                        setState(() => _ocultarSenha = !_ocultarSenha),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              //lembrar de mim
              Row(
                children: [
                  Checkbox(
                    value: _lembrar,
                    onChanged: (v) => setState(() => _lembrar = v ?? false),
                    activeColor: azulPrincipal,
                    side: const BorderSide(color: azulPrincipal, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Text('Lembrar de mim',
                      style: GoogleFonts.poppins(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 10),

              //esqueceu a senha
              TextButton(
                onPressed: () {
                  Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const TelaEsqueceuSenha()),
);
                },
                child: Text(
                  'Esqueceu a senha?',
                  style: GoogleFonts.poppins(
                      fontSize: 15, color: Colors.black87),
                ),
              ),
              const SizedBox(height: 20),

              //botao login
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _carregando ? null : _entrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azulPrincipal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text('Login',
                      style: GoogleFonts.poppins(
                          fontSize: 22, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 14),

              //botao cadastro
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const TelaCadastro()),
);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: azulPrincipal,
                    side: const BorderSide(color: azulPrincipal),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text('Cadastre-se',
                      style: GoogleFonts.poppins(
                          fontSize: 20, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
