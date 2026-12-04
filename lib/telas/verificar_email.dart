import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../componentes/logo.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import 'login.dart';

class TelaVerificarEmail extends StatefulWidget {
  const TelaVerificarEmail({super.key});

  @override
  State<TelaVerificarEmail> createState() => _TelaVerificarEmailState();
}

class _TelaVerificarEmailState extends State<TelaVerificarEmail> {
  bool _ocupado = false;

  Future<void> _executar(Future<void> Function() acao) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    await acao();
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    return CartaoAcesso(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          const Align(alignment: Alignment.centerLeft, child: Logo(tamanho: 44)),
          const H1('Confirme seu e-mail'),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Enviamos um link de confirmação para '),
              TextSpan(text: loja.me?.email ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
              const TextSpan(text: '. Abra o link e depois toque em “Já confirmei”.'),
            ]),
            style: nunito(context),
          ),
          Text('Não recebeu? Confira a caixa de spam ou peça outro link.', style: pequenoMudo(context)),
          Botao(_ocupado ? 'Verificando…' : 'Já confirmei', onPressed: _ocupado ? null : () => _executar(loja.jaConfirmei)),
          Botao('Reenviar e-mail', ghost: true, onPressed: _ocupado ? null : () => _executar(loja.reenviarVerificacao)),
          Center(child: LinkTexto('Sair', onTap: loja.sair)),
        ],
      ),
    );
  }
}
