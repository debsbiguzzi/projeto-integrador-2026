import 'package:flutter/material.dart';

import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';
import 'comuns.dart';
import 'logo.dart';

class PecaCard extends StatelessWidget {
  const PecaCard(this.p, {super.key, required this.admin});
  final Peca p;
  final bool admin;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final pal = Paleta.of(context);
    final dono = loja.consById(p.cons);
    final d = dias(p.entrada);
    final atrasada = p.parada;
    final celular = estreito(context);
    final lado = celular ? 72.0 : 92.0;
    final pequeno = nunito(context, size: 14);

    final foto = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: lado,
        height: lado,
        color: pal.sec,
        child: p.foto != null
            ? Image.memory(p.foto!, fit: BoxFit.cover)
            : Center(child: CustomPaint(size: const Size(46, 46), painter: CamisaPainter(pal))),
      ),
    );

    final quando = switch (p.estado) {
      Estado.vendida => 'Vendida há ${dias(p.venda ?? DateTime.now())} dias',
      Estado.pendente => 'Enviada há ${diasTxt(d)}',
      _ => '${diasTxt(d)} em estoque',
    };

    final meta = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        H3(p.nome),
        Text('${p.tipo} · ${p.marca ?? 'Sem marca'} · Tam. ${p.tam} · ${p.cat.join(', ')}',
            style: pequenoMudo(context)),
        if (admin)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Doador: ', style: pequeno),
              LinkTexto(dono.nome, onTap: () => loja.ir(Tela.consig, perfil: dono.id)),
            ],
          ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [Text('$quando · ', style: pequeno), Etiqueta(p.estado)],
        ),
        if (atrasada)
          Text(
            'Tempo máximo de estoque excedido ($d de $kPrazoMax dias). Aviso enviado por e-mail/SMS.',
            style: nunito(context, size: 14, peso: FontWeight.w800, cor: pal.bad),
          ),
      ],
    );

    final preco = Text(p.valor > 0 ? brl(p.valor) : 'Valor a definir', style: fredoka(context, 20));
    final Widget? controle = !admin
        ? null
        : p.estado == Estado.pendente
            ? Botao('Aprovar', sm: true, onPressed: () => loja.aprovar(p))
            : SeletorEstado(p);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: atrasada ? pal.bad : pal.line, width: 1.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: celular
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(children: [foto, const SizedBox(width: 14), Expanded(child: meta)]),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [preco, ?controle],
                ),
              ],
            )
          : Row(
              children: [
                foto,
                const SizedBox(width: 14),
                Expanded(child: meta),
                const SizedBox(width: 14),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 8,
                  children: [preco, ?controle],
                ),
              ],
            ),
    );
  }
}

class SeletorEstado extends StatelessWidget {
  const SeletorEstado(this.p, {super.key});
  final Peca p;

  static const _simbolo = {Estado.disponivel: '✔', Estado.reservada: 'R', Estado.vendida: '×'};

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final pal = Paleta.of(context);
    return Semantics(
      container: true,
      label: 'Estado da peça',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (final e in _simbolo.keys)
            Builder(builder: (context) {
              final on = p.estado == e;
              final forma = RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: on ? pal.pri : pal.line, width: 1.5),
              );
              return Tooltip(
                message: e.label,
                child: Material(
                  color: on ? pal.pri : pal.bg,
                  shape: forma,
                  child: InkWell(
                    customBorder: forma,
                    onTap: () => loja.mudarEstado(p, e),
                    child: SizedBox(
                      width: 40,
                      height: 36,
                      child: Center(
                        child: Text(_simbolo[e]!,
                            style: nunito(context, size: 13, peso: FontWeight.w800, cor: on ? pal.priInk : pal.ink)),
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
