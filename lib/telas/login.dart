import 'package:flutter/material.dart';

import '../componentes/comuns.dart';
import '../componentes/logo.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String _erro = '';
  bool _entrando = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_entrando || !_form.currentState!.validate()) return;
    setState(() {
      _entrando = true;
      _erro = '';
    });
    final erro = await LojaScope.read(context).entrar(_email.text, _senha.text);
    if (!mounted) return;
    setState(() {
      _entrando = false;
      _erro = erro ?? '';
    });
  }

  void _demo(String id) {
    final u = LojaScope.read(context).usuarios.firstWhere((u) => u.id == id);
    setState(() {
      _email.text = u.email;
      _senha.text = u.senha;
      _erro = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    return Scaffold(
      backgroundColor: p.soft,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: p.bg,
                border: Border.all(color: p.line, width: 1.5),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 50, offset: Offset(0, 20))],
              ),
              child: Form(
                key: _form,
                child: AutofillGroup(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      const Align(alignment: Alignment.centerLeft, child: Logo(tamanho: 44)),
                      const H1('Entrar no SmartBrechó'),
                      Text('Mesma tela para administradores e clientes.', style: pequenoMudo(context)),
                      Campo(
                        'E-mail',
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.username],
                          validator: obrigatorio,
                        ),
                      ),
                      Campo(
                        'Senha',
                        TextFormField(
                          controller: _senha,
                          obscureText: true,
                          autofillHints: const [AutofillHints.password],
                          validator: obrigatorio,
                          onFieldSubmitted: (_) => _entrar(),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                        child: Text(_erro, style: nunito(context, size: 14, cor: p.bad)),
                      ),
                      Botao(_entrando ? 'Entrando…' : 'Entrar', onPressed: _entrando ? null : _entrar),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(12)),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('Contas de demonstração (dados fictícios):', style: nunito(context, size: 14)),
                            const SizedBox(width: double.infinity, height: 4),
                            LinkTexto('Admin 1', onTap: () => _demo('admin1')),
                            Text('  ·  ', style: nunito(context, size: 14)),
                            LinkTexto('Admin 2', onTap: () => _demo('admin2')),
                            Text('  ·  ', style: nunito(context, size: 14)),
                            LinkTexto('Cliente (Ana)', onTap: () => _demo('c1')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
