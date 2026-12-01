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
      setState(() => _erro = e.message ?? 'Falha na autenticação');
    } catch (_) {
      setState(() => _erro = 'Erro inesperado ao autenticar');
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
              onPressed: () => setState(() => _modoCadastro = !_modoCadastro),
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
