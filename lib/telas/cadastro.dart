import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../componentes/comuns.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key, required this.admin, this.peca});
  final bool admin;
  final Peca? peca;

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  static const _cats = ['Feminino', 'Masculino', 'Unissex', 'Calçado', 'Acessório', 'Outro'];
  static const _canais = ['Loja física', 'Instagram'];

  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _tipo = TextEditingController();
  final _marca = TextEditingController();
  final _tam = TextEditingController();
  final _outro = TextEditingController();
  final _valor = TextEditingController();
  final _sel = <String>{};
  final _pub = <String>{};
  String? _cons;
  Uint8List? _foto;
  String? _fotoNome;
  String _erro = '';

  bool get _editando => widget.peca != null;

  @override
  void initState() {
    super.initState();
    final p = widget.peca;
    if (p == null) return;
    _nome.text = p.nome;
    _tipo.text = p.tipo;
    _marca.text = p.marca ?? '';
    _tam.text = p.tam;
    final outros = [for (final c in p.cat) if (!_cats.contains(c)) c];
    for (final c in p.cat) {
      _sel.add(_cats.contains(c) ? c : 'Outro');
    }
    if (outros.isNotEmpty) _outro.text = outros.join(', ');
    _cons = p.cons;
    _valor.text = p.valor > 0 ? p.valor.toStringAsFixed(2).replaceAll('.', ',') : '';
    _pub.addAll(p.pub);
    _foto = p.foto;
    _fotoNome = p.foto == null ? null : 'Foto atual';
  }

  @override
  void dispose() {
    for (final c in [_nome, _tipo, _marca, _tam, _outro, _valor]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _escolherFoto() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 480,
      maxHeight: 480,
      imageQuality: 72,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (!mounted) return;
    setState(() {
      _foto = bytes;
      _fotoNome = x.name;
    });
  }

  bool _salvando = false;

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_sel.isEmpty) {
      setState(() => _erro = 'Escolha ao menos uma categoria.');
      return;
    }
    if (_salvando) return;
    final loja = LojaScope.read(context);
    final admin = widget.admin;
    final outro = _outro.text.trim();
    final marca = _marca.text.trim();
    setState(() => _salvando = true);
    final original = widget.peca;
    final peca = Peca(
      id: original?.id ?? '',
      nome: _nome.text.trim(),
      tipo: _tipo.text.trim(),
      marca: marca.isEmpty ? null : marca,
      tam: _tam.text.trim(),
      cat: [for (final c in _sel) c == 'Outro' ? (outro.isEmpty ? 'Outro' : outro) : c],
      cons: admin ? _cons! : loja.me!.id,
      entrada: original?.entrada ?? DateTime.now(),
      valor: admin ? lerValor(_valor.text)! : 0,
      estado: original?.estado ?? (admin ? Estado.disponivel : Estado.pendente),
      venda: original?.venda,
      pago: original?.pago ?? false,
      pub: admin ? [for (final x in _canais) if (_pub.contains(x)) x] : const [],
      foto: _foto,
    );
    final ok = original != null
        ? await loja.editarPeca(original, peca)
        : await loja.adicionar(
            peca,
            admin ? 'Peça salva e já aparece no estoque.' : 'Peça enviada! Ela aparece em “Em solicitação”.',
          );
    if (!mounted) return;
    setState(() => _salvando = false);
    if (!ok) return;
    if (original != null) {
      Navigator.of(context).pop();
    } else if (admin) {
      loja.ir(Tela.estoque, filtro: Filtro.todos);
    } else {
      loja.ir(Tela.perfil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    final loja = LojaScope.of(context);
    final celular = estreito(context);
    Widget linha(Widget a, Widget b) => celular
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [a, b])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: a), const SizedBox(width: 14), Expanded(child: b)],
          );
    final rotulo = nunito(context, size: 14, peso: FontWeight.w700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _editando
            ? topo(context, 'Editar peça', sub: 'As alterações ficam registradas no histórico.')
            : topo(context, 'Cadastrar peça',
                sub: 'A data de entrada é registrada automaticamente ao salvar; '
                    'o prazo máximo ($kPrazoMax dias) conta a partir dela.'),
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
                    'Foto',
                    Row(
                      children: [
                        Botao(_foto == null ? 'Escolher foto' : 'Trocar foto',
                            sm: true, ghost: true, onPressed: _escolherFoto),
                        const SizedBox(width: 12),
                        if (_foto != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(_foto!, width: 48, height: 48, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(_fotoNome ?? 'Nenhuma foto selecionada',
                              overflow: TextOverflow.ellipsis, style: pequenoMudo(context)),
                        ),
                      ],
                    ),
                  ),
                  linha(
                    Campo('Nome da peça',
                        TextFormField(controller: _nome, validator: obrigatorio,
                            decoration: const InputDecoration(hintText: 'Ex.: Vestido de tule'))),
                    Campo('Tipo de peça',
                        TextFormField(controller: _tipo, validator: obrigatorio,
                            decoration: const InputDecoration(hintText: 'Ex.: Vestido'))),
                  ),
                  linha(
                    Campo('Marca (opcional)', TextFormField(controller: _marca)),
                    Campo('Tamanho',
                        TextFormField(controller: _tam, validator: obrigatorio,
                            decoration: const InputDecoration(hintText: 'Ex.: 4 anos'))),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('Categoria (múltipla escolha)', style: rotulo),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in _cats)
                            Pilula(
                              rotulo: c,
                              ativo: _sel.contains(c),
                              onTap: () => setState(() {
                                if (!_sel.remove(c)) _sel.add(c);
                                _erro = '';
                              }),
                            ),
                        ],
                      ),
                      if (_sel.contains('Outro'))
                        TextFormField(
                          controller: _outro,
                          decoration: const InputDecoration(hintText: 'Escreva o tipo'),
                        ),
                    ],
                  ),
                  if (widget.admin) ...[
                    linha(
                      Campo(
                        'Consignante',
                        DropdownButtonFormField<String>(
                          initialValue: loja.consignantes.any((c) => c.id == _cons) ? _cons : null,
                          isExpanded: true,
                          hint: const Text('Selecione…'),
                          items: [
                            for (final c in loja.consignantes)
                              DropdownMenuItem(value: c.id, child: Text(c.nome)),
                          ],
                          onChanged: (v) => setState(() => _cons = v),
                          validator: (v) => v == null ? 'Selecione um consignante.' : null,
                        ),
                      ),
                      Campo(
                        r'Valor (R$)',
                        TextFormField(
                          controller: _valor,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            final n = lerValor(v ?? '');
                            if (n == null) return 'Informe um valor.';
                            if (n < 0) return 'O valor não pode ser negativo.';
                            return null;
                          },
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Publicado em', style: rotulo),
                        for (final x in _canais)
                          CheckboxListTile(
                            value: _pub.contains(x),
                            onChanged: (on) => setState(() => on == true ? _pub.add(x) : _pub.remove(x)),
                            title: Text(x, style: nunito(context, peso: FontWeight.w600)),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                  if (_erro.isNotEmpty) Text(_erro, style: nunito(context, size: 14, cor: p.bad)),
                  Botao(
                    _editando
                        ? 'Salvar alterações'
                        : widget.admin
                            ? 'Salvar no estoque'
                            : 'Enviar para aprovação',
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
