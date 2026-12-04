import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/tema.dart';
import '../modelos/modelos.dart';

Widget topo(BuildContext c, String titulo, {String? sub, bool subGrande = false, Widget? acao}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              H1(titulo),
              if (sub != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(sub,
                      style: subGrande ? nunito(c, cor: Paleta.of(c).mute) : pequenoMudo(c)),
                ),
            ],
          ),
        ),
        if (acao != null) ...[const SizedBox(width: 12), acao],
      ],
    ),
  );
}

class H1 extends StatelessWidget {
  const H1(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Text(
        texto,
        style: fredoka(context, (MediaQuery.sizeOf(context).width * 0.04).clamp(26.0, 34.0)),
      );
}

class H2 extends StatelessWidget {
  const H2(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Text(texto, style: fredoka(context, 20));
}

class H3 extends StatelessWidget {
  const H3(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) =>
      Text(texto, style: nunito(context, peso: FontWeight.w800).copyWith(height: 1.1));
}

class Campo extends StatelessWidget {
  const Campo(this.rotulo, this.campo, {super.key});
  final String rotulo;
  final Widget campo;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [Text(rotulo, style: nunito(context, size: 14, peso: FontWeight.w700)), campo],
      );
}

class Botao extends StatelessWidget {
  const Botao(this.rotulo, {super.key, required this.onPressed, this.sm = false, this.ghost = false});
  final String rotulo;
  final VoidCallback? onPressed;
  final bool sm, ghost;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: ghost ? p.soft : p.pri,
        foregroundColor: ghost ? p.ink : p.priInk,
        minimumSize: Size(0, sm ? 36 : 46),
        padding: EdgeInsets.symmetric(horizontal: sm ? 12 : 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(sm ? 10 : 12)),
        textStyle: GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: sm ? 14 : 16),
      ),
      child: Text(rotulo),
    );
  }
}

class LinkTexto extends StatelessWidget {
  const LinkTexto(this.texto, {super.key, required this.onTap, this.tamanho = 14});
  final String texto;
  final VoidCallback onTap;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Text(
        texto,
        style: nunito(context, size: tamanho, peso: FontWeight.w700, cor: p.pri)
            .copyWith(decoration: TextDecoration.underline, decorationColor: p.pri),
      ),
    );
  }
}

class Pilula extends StatelessWidget {
  const Pilula({super.key, required this.rotulo, required this.ativo, required this.onTap, this.contagem});
  final String rotulo;
  final bool ativo;
  final VoidCallback onTap;
  final int? contagem;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    final cor = ativo ? p.priInk : p.ink;
    final forma = StadiumBorder(side: BorderSide(color: ativo ? p.pri : p.line, width: 1.5));
    return Semantics(
      selected: ativo,
      child: Material(
        color: ativo ? p.pri : p.bg,
        shape: forma,
        child: InkWell(
          customBorder: forma,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(rotulo, style: nunito(context, size: 14, peso: FontWeight.w700, cor: cor)),
                  if (contagem != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text('$contagem',
                          style: nunito(context, size: 14, peso: FontWeight.w700, cor: cor.withValues(alpha: .7))),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum KpiCor { a, b, c, padrao }

class Kpi extends StatelessWidget {
  const Kpi({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.nota,
    this.cor = KpiCor.padrao,
    this.onTap,
  });
  final String rotulo, valor, nota;
  final KpiCor cor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    final (fundo, tinta) = switch (cor) {
      KpiCor.a => (p.pri, p.priInk),
      KpiCor.b => (p.sec, p.ink),
      KpiCor.c => (p.sage, p.ink),
      KpiCor.padrao => (p.soft, p.ink),
    };
    final raio = BorderRadius.circular(18);
    final tamValor = (MediaQuery.sizeOf(context).width * 0.034).clamp(26.0, 34.0);
    return Material(
      color: fundo,
      borderRadius: raio,
      child: InkWell(
        borderRadius: raio,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 128),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(rotulo, style: nunito(context, peso: FontWeight.w700, cor: tinta)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(valor, maxLines: 1, style: fredoka(context, tamValor, cor: tinta).copyWith(height: 1)),
                ),
                Text(nota, style: nunito(context, size: 13, cor: tinta.withValues(alpha: .8))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Grade extends StatelessWidget {
  const Grade({super.key, required this.minimo, required this.gap, required this.children});
  final double minimo, gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, cons) {
        if (children.isEmpty) return const SizedBox.shrink();
        final w = cons.maxWidth;
        final cols = math.min(math.max(1, ((w + gap) / (minimo + gap)).floor()), children.length);
        final largura = ((w - gap * (cols - 1)) / cols).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final ch in children) SizedBox(width: largura, child: ch)],
        );
      });
}

class Painel extends StatelessWidget {
  const Painel({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          border: Border.all(color: Paleta.of(context).line, width: 1.5),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class Info extends StatelessWidget {
  const Info(this.rotulo, this.valor, {super.key});
  final String rotulo, valor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: Paleta.of(context).soft, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rotulo, style: pequenoMudo(context)),
            Text(valor, style: nunito(context, size: 18, peso: FontWeight.w700)),
          ],
        ),
      );
}

class Lista extends StatelessWidget {
  const Lista(this.itens, {super.key});
  final List<Widget> itens;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: itens);
}

class Vazio extends StatelessWidget {
  const Vazio(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        border: Border.all(color: p.line, width: 1.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(texto, textAlign: TextAlign.center, style: nunito(context, cor: p.mute)),
    );
  }
}

class Etiqueta extends StatelessWidget {
  const Etiqueta(this.estado, {super.key});
  final Estado estado;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    final (fundo, tinta) = switch (estado) {
      Estado.disponivel => (p.ok.withValues(alpha: .18), p.ok),
      Estado.reservada => (p.warn.withValues(alpha: .22), p.warn),
      Estado.vendida => (p.mute.withValues(alpha: .20), p.ink),
      Estado.pendente => (p.acc.withValues(alpha: .20), p.acc),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(8)),
      child: Text(estado.label, style: nunito(context, size: 13, peso: FontWeight.w800, cor: tinta)),
    );
  }
}

Future<T?> abrirPagina<T>(BuildContext context, Widget conteudo) => Navigator.of(context).push<T>(
      MaterialPageRoute(builder: (ctx) {
        final pad = (MediaQuery.sizeOf(ctx).width * 0.03).clamp(18.0, 36.0);
        return Scaffold(
          appBar: AppBar(),
          body: ListView(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: conteudo),
              ),
            ],
          ),
        );
      }),
    );

Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String acao = 'Excluir',
}) async {
  final p = Paleta.of(context);
  final resposta = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: p.bg,
      title: Text(titulo, style: fredoka(ctx, 20)),
      content: Text(mensagem, style: nunito(ctx)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.bad, foregroundColor: p.bg),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(acao),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
