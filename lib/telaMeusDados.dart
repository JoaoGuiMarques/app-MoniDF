import 'package:material_ui/material_ui.dart';
import 'tema.dart';
import 'servicos/servicoAuth.dart';
import 'servicos/erros.dart';
import 'servicos/repositorioPerfil.dart';
import 'telaInicial.dart';

//TELA
class MeusDadosScreen extends StatefulWidget {
  const MeusDadosScreen({super.key});

  @override
  State<MeusDadosScreen> createState() => _MeusDadosScreenState();
}

class _MeusDadosScreenState extends State<MeusDadosScreen> {
  // Controllers: guardam o que o usuario digitou em cada campo
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    RepositorioPerfil.meuPerfil().then((p) {
      if (!mounted) return;
      _nomeController.text = (p['nome'] as String?) ?? '';
      _telefoneController.text = (p['telefone'] as String?) ?? '';
      _emailController.text = (p['email'] as String?) ?? '';
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _salvar() async {
    try {
      await RepositorioPerfil.atualizar(
        nome: _nomeController.text.trim(),
        telefone: _telefoneController.text.trim(),
      );
      if (_senhaController.text.isNotEmpty) {
        if (_senhaController.text.length < 6) {
          _aviso('A senha precisa ter pelo menos 6 caracteres');
          return;
        }
        await ServicoAuth.trocarSenha(_senhaController.text);
        _senhaController.clear();
      }
      if (!mounted) return;
      _aviso('Dados salvos');
    } catch (e) {
      if (!mounted) return;
      _aviso('Erro ao salvar: $e');
    }
  }

  Future<void> _excluirConta() async {
    final senhaController = TextEditingController();
    final senha = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir conta?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Isso apaga seus dados e não pode ser desfeito. '
              'Digite sua senha para confirmar.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: senhaController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Senha atual'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, senhaController.text),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (senha == null || senha.isEmpty) return;
    try {
      await ServicoAuth.excluirConta(senhaAtual: senha);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TelaInicial()),
        (route) => false,
      );
    } on ErroApp catch (e) {
      if (!mounted) return;
      _aviso(e.message);
    } catch (e) {
      if (!mounted) return;
      _aviso('Erro ao excluir: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textoEscuro),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Meus Dados',
          style: TextStyle(
            color: textoEscuro,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              CampoTexto(
                hint: 'Nome',
                icone: Icons.person_outline,
                controller: _nomeController,
                teclado: TextInputType.name,
              ),
              const SizedBox(height: 32),
              CampoTexto(
                hint: 'Telefone',
                icone: Icons.phone,
                controller: _telefoneController,
                teclado: TextInputType.phone,
              ),
              const SizedBox(height: 32),
              CampoTexto(
                hint: 'E-mail',
                icone: Icons.person_outline,
                controller: _emailController,
                teclado: TextInputType.emailAddress,
              ),
              const SizedBox(height: 32),
              CampoTexto(
                hint: 'Senha',
                icone: Icons.lock,
                controller: _senhaController,
                senha: true,
              ),
              const SizedBox(height: 40),

              // Botão Salvar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _salvar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azulPrincipal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Salvar',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Excluir conta
              TextButton(
                onPressed: _excluirConta,
                child: const Text(
                  'Excluir conta',
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget reutilizavel
class CampoTexto extends StatelessWidget {
  final String hint;
  final IconData icone;
  final bool senha;
  final TextInputType teclado;
  final TextEditingController? controller;

  const CampoTexto({
    super.key,
    required this.hint,
    required this.icone,
    this.senha = false,
    this.teclado = TextInputType.text,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: senha, // esconde a senha
      keyboardType: teclado,
      style: const TextStyle(color: textoEscuro, fontSize: 16),
      decoration: InputDecoration(
        filled: true,
        fillColor: azulClaro,
        hintText: hint,
        hintStyle: const TextStyle(color: azulPrincipal, fontSize: 16),
        prefixIcon: Icon(icone, color: azulPrincipal),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none, 
        ),
      ),
    );
  }
}
