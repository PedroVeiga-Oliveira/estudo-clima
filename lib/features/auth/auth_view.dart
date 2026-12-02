import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _modoCadastro = false;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  String _traduzirErroAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'O formato do e-mail é inválido.';
      case 'user-disabled':
        return 'Esta conta foi desativada.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      case 'operation-not-allowed':
        return 'Login com e-mail e senha não está ativado no Firebase.';
      case 'network-request-failed':
        return 'Sem conexão com a internet. Verifique sua rede e tente novamente.';
      case 'too-many-requests':
        return 'Muitas tentativas seguidas. Aguarde alguns instantes.';
      case 'channel-error':
        return 'Preencha o e-mail e a senha para continuar.';
      default:
        return 'Falha na autenticação (${e.code}).';
    }
  }

  Future<void> _submeter() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      final email = _emailController.text.trim();
      final senha = _senhaController.text.trim();
      if (_modoCadastro) {
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: senha,
        );
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: senha);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _erro = _traduzirErroAuth(e));
    } catch (_) {
      setState(() => _erro = 'Erro inesperado ao autenticar.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modoCadastro ? 'Criar conta' : 'Entrar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha'),
            ),
            if (_erro != null) ...[
              const SizedBox(height: 8),
              Text(_erro!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 12),
            _carregando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _submeter,
                    child: Text(_modoCadastro ? 'Cadastrar' : 'Entrar'),
                  ),
            TextButton(
              onPressed: () => setState(() {
                _modoCadastro = !_modoCadastro;
                _erro = null;
              }),
              child: Text(
                _modoCadastro
                    ? 'Já tenho conta? Entrar'
                    : 'Não tem conta? Cadastrar',
              ),
            ),
          ],
        ),
      ),
    );
  }
}