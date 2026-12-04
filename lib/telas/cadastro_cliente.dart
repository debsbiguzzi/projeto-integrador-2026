import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../componentes/dados_cliente.dart';
import '../componentes/logo.dart';
import '../componentes/politica.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';
import 'login.dart';

class TelaCompletarCadastro extends StatefulWidget {
  const TelaCompletarCadastro({super.key});

  @override
  State<TelaCompletarCadastro> createState() => _TelaCompletarCadastroState();
}

class _TelaCompletarCadastroState extends State<TelaCompletarCadastro> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _tel = TextEditingController();
  Modo _modo = Modo.consignacao;
  bool _enviando = false;

  @override
  void dispose() {
    _nome.dispose();
    _tel.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando || !_form.currentState!.validate()) return;
    setState(() => _enviando = true);
    await LojaScope.read(context).enviarSolicitacao(nome: _nome.text, tel: _tel.text, modo: _modo);
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    return CartaoAcesso(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            const Align(alignment: Alignment.centerLeft, child: Logo(tamanho: 44)),
            const H1('Complete seu cadastro'),
            Text(
              'O e-mail ${loja.me?.email ?? ''} ainda não está ligado a uma consignante da loja. '
              'Preencha seus dados para pedir o cadastro.',
              style: pequenoMudo(context),
            ),
            CamposDadosCliente(
              nome: _nome,
              tel: _tel,
              modo: _modo,
              aoMudarModo: (m) => setState(() => _modo = m),
            ),
            CampoAceite(),
            Botao(_enviando ? 'Enviando…' : 'Enviar para aprovação', onPressed: _enviando ? null : _enviar),
            Center(child: LinkTexto('Sair', onTap: loja.sair)),
          ],
        ),
      ),
    );
  }
}

class TelaCadastroEmAnalise extends StatelessWidget {
  const TelaCadastroEmAnalise({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final nome = loja.minhaSolicitacao?.nome.split(' ').first ?? '';
    return CartaoAcesso(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          const Align(alignment: Alignment.centerLeft, child: Logo(tamanho: 44)),
          const H1('Cadastro em análise'),
          Text(
            'Recebemos seus dados${nome.isEmpty ? '' : ', $nome'}. A Garimpinhos vai conferir e liberar seu acesso. '
            'Esta tela atualiza sozinha quando o cadastro for aprovado.',
            style: nunito(context),
          ),
          Center(child: LinkTexto('Sair', onTap: loja.sair)),
        ],
      ),
    );
  }
}
