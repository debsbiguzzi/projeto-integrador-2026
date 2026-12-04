import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../core/regras.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaFormConsignante extends StatefulWidget {
  const TelaFormConsignante({super.key, this.consignante});
  final Consignante? consignante;

  @override
  State<TelaFormConsignante> createState() => _TelaFormConsignanteState();
}

class _TelaFormConsignanteState extends State<TelaFormConsignante> {
  static final _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _tel = TextEditingController();
  final _credito = TextEditingController();
  Modo _modo = Modo.consignacao;
  bool _salvando = false;

  bool get _editando => widget.consignante != null;

  @override
  void initState() {
    super.initState();
    final c = widget.consignante;
    if (c == null) return;
    _nome.text = c.nome;
    _email.text = c.email;
    _tel.text = c.tel;
    _modo = c.modo;
    _credito.text = c.credito > 0 ? c.credito.toStringAsFixed(2).replaceAll('.', ',') : '';
  }

  @override
  void dispose() {
    for (final c in [_nome, _email, _tel, _credito]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validarEmail(String? v) {
    final e = (v ?? '').trim().toLowerCase();
    if (e.isEmpty) return 'Preencha este campo.';
    if (!_formatoEmail.hasMatch(e)) return 'E-mail inválido.';
    if (LojaScope.read(context).emailEmUso(e, excetoId: widget.consignante?.id)) {
      return 'Já existe uma consignante com este e-mail.';
    }
    return null;
  }

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;
    final loja = LojaScope.read(context);
    setState(() => _salvando = true);
    final nova = Consignante(
      id: widget.consignante?.id ?? '',
      nome: _nome.text.trim(),
      email: _email.text.trim().toLowerCase(),
      tel: _tel.text.trim(),
      modo: _modo,
      credito: _credito.text.trim().isEmpty ? 0 : lerValor(_credito.text)!,
    );
    final ok = await loja.salvarConsignante(widget.consignante, nova);
    if (!mounted) return;
    setState(() => _salvando = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final celular = estreito(context);
    Widget linha(Widget a, Widget b) => celular
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [a, b])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: a), const SizedBox(width: 14), Expanded(child: b)],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        topo(
          context,
          _editando ? 'Editar consignante' : 'Nova consignante',
          sub: 'A cliente entra no app com este e-mail. Ele precisa ser o mesmo da conta dela no Firebase.',
        ),
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Campo(
                    'Nome completo',
                    TextFormField(
                      controller: _nome,
                      maxLength: 100,
                      validator: obrigatorio,
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  linha(
                    Campo(
                      'E-mail',
                      TextFormField(
                        controller: _email,
                        maxLength: 120,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validarEmail,
                      ),
                    ),
                    Campo(
                      'Telefone',
                      TextFormField(
                        controller: _tel,
                        maxLength: 20,
                        keyboardType: TextInputType.phone,
                        validator: obrigatorio,
                        decoration: const InputDecoration(hintText: '(11) 91234-5678'),
                      ),
                    ),
                  ),
                  linha(
                    Campo(
                      'Modo',
                      DropdownButtonFormField<Modo>(
                        initialValue: _modo,
                        isExpanded: true,
                        items: [
                          for (final m in Modo.values)
                            DropdownMenuItem(value: m, child: Text(m.label[0].toUpperCase() + m.label.substring(1))),
                        ],
                        onChanged: (m) => setState(() => _modo = m ?? _modo),
                      ),
                    ),
                    Campo(
                      r'Crédito na loja (R$)',
                      TextFormField(
                        controller: _credito,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: '0,00'),
                        validator: (v) {
                          if ((v ?? '').trim().isEmpty) return null;
                          final n = lerValor(v!);
                          if (n == null) return 'Valor inválido.';
                          if (n < 0) return 'O valor não pode ser negativo.';
                          return null;
                        },
                      ),
                    ),
                  ),
                  Botao(
                    _editando ? 'Salvar alterações' : 'Cadastrar consignante',
                    onPressed: _salvando ? null : _salvar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
