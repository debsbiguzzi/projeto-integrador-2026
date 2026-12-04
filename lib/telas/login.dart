import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../componentes/dados_cliente.dart';
import '../componentes/logo.dart';
import '../componentes/politica.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

enum _Modo { entrar, criar, recuperar }

const _rotuloCriarConta = 'Criar conta';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  static final _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const _senhaMinima = 8;

  var _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  final _nome = TextEditingController();
  final _tel = TextEditingController();
  Modo _participacao = Modo.consignacao;
  _Modo _modo = _Modo.entrar;
  String _erro = '';
  String _aviso = '';
  bool _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    _nome.dispose();
    _tel.dispose();
    super.dispose();
  }

  void _irPara(_Modo modo) {
    if (_enviando) return;
    setState(() {
      _form = GlobalKey<FormState>();
      _modo = modo;
      _erro = '';
      _aviso = '';
      _senha.clear();
      _confirmacao.clear();
    });
  }

  String? _validarEmail(String? v) {
    final e = (v ?? '').trim();
    if (e.isEmpty) return 'Preencha este campo.';
    if (_modo != _Modo.entrar && !_formatoEmail.hasMatch(e)) return 'E-mail inválido.';
    return null;
  }

  String? _validarSenha(String? v) {
    if (v == null || v.isEmpty) return 'Preencha este campo.';
    if (_modo == _Modo.criar && v.length < _senhaMinima) return 'Use pelo menos $_senhaMinima caracteres.';
    return null;
  }

  String? _validarConfirmacao(String? v) => v != _senha.text ? 'As senhas não são iguais.' : null;

  Future<void> _enviar() async {
    if (_enviando || !_form.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _erro = '';
      _aviso = '';
    });
    final loja = LojaScope.read(context);
    final erro = switch (_modo) {
      _Modo.entrar => await loja.entrar(_email.text, _senha.text),
      _Modo.criar => await loja.criarConta(
          _email.text,
          _senha.text,
          nome: _nome.text,
          tel: _tel.text,
          modo: _participacao,
        ),
      _Modo.recuperar => await loja.redefinirSenha(_email.text),
    };
    if (!mounted) return;
    setState(() {
      _enviando = false;
      _erro = erro ?? '';
      if (erro == null && _modo == _Modo.recuperar) {
        _aviso = 'Se este e-mail estiver cadastrado, você vai receber um link para criar uma nova senha. '
            'Confira também a caixa de spam.';
      }
    });
  }

  (String, String, String) get _textos => switch (_modo) {
        _Modo.entrar => ('Entrar no SmartBrechó', 'Entrar', 'Entrando…'),
        _Modo.criar => (_rotuloCriarConta, _rotuloCriarConta, 'Criando conta…'),
        _Modo.recuperar => ('Recuperar senha', 'Enviar link', 'Enviando…'),
      };

  List<Widget> _introducao(BuildContext context) => switch (_modo) {
        _Modo.entrar => const [],
        _Modo.criar => [
            Text(
              'Para consignantes e doadoras. Depois que você confirmar o e-mail, a loja analisa seu cadastro.',
              style: pequenoMudo(context),
            ),
            CamposDadosCliente(
              nome: _nome,
              tel: _tel,
              modo: _participacao,
              aoMudarModo: (m) => setState(() => _participacao = m),
            ),
          ],
        _Modo.recuperar => [
            Text(
              'Informe seu e-mail. Vamos enviar um link para você criar uma nova senha.',
              style: pequenoMudo(context),
            ),
          ],
      };

  Widget _campoEmail() => Campo(
        'E-mail',
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          validator: _validarEmail,
          onFieldSubmitted: _modo == _Modo.recuperar ? (_) => _enviar() : null,
        ),
      );

  Widget _campoSenha() => Campo(
        'Senha',
        TextFormField(
          controller: _senha,
          obscureText: true,
          autofillHints: [_modo == _Modo.criar ? AutofillHints.newPassword : AutofillHints.password],
          validator: _validarSenha,
          onFieldSubmitted: _modo == _Modo.entrar ? (_) => _enviar() : null,
        ),
      );

  List<Widget> _camposSenha() => switch (_modo) {
        _Modo.entrar => [
            _campoSenha(),
            Align(
              alignment: Alignment.centerRight,
              child: LinkTexto('Esqueci minha senha', onTap: () => _irPara(_Modo.recuperar)),
            ),
          ],
        _Modo.criar => [
            _campoSenha(),
            Campo(
              'Confirmar senha',
              TextFormField(
                controller: _confirmacao,
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: _validarConfirmacao,
                onFieldSubmitted: (_) => _enviar(),
              ),
            ),
            CampoAceite(),
          ],
        _Modo.recuperar => const [],
      };

  Widget _rodape(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: switch (_modo) {
          _Modo.entrar => [
              Text('Ainda não tem conta? ', style: pequenoMudo(context)),
              LinkTexto(_rotuloCriarConta, onTap: () => _irPara(_Modo.criar)),
            ],
          _Modo.criar => [
              Text('Já tem conta? ', style: pequenoMudo(context)),
              LinkTexto('Entrar', onTap: () => _irPara(_Modo.entrar)),
            ],
          _Modo.recuperar => [LinkTexto('Voltar para o login', onTap: () => _irPara(_Modo.entrar))],
        },
      );

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    final (titulo, botao, botaoEnviando) = _textos;

    return CartaoAcesso(
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              const Align(alignment: Alignment.centerLeft, child: Logo(tamanho: 44)),
              H1(titulo),
              ..._introducao(context),
              _campoEmail(),
              ..._camposSenha(),
              if (_erro.isNotEmpty) Text(_erro, style: nunito(context, size: 14, cor: p.bad)),
              if (_aviso.isNotEmpty) Text(_aviso, style: nunito(context, size: 14, peso: FontWeight.w700, cor: p.ok)),
              Botao(_enviando ? botaoEnviando : botao, onPressed: _enviando ? null : _enviar),
              _rodape(context),
            ],
          ),
        ),
      ),
    );
  }
}

class CartaoAcesso extends StatelessWidget {
  const CartaoAcesso({super.key, required this.child});
  final Widget child;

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
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}