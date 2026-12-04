import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';
import '../telas/cadastro.dart';
import 'comuns.dart';
import 'logo.dart';

class PecaCard extends StatelessWidget {
  const PecaCard(this.p, {super.key, required this.admin});
  final Peca p;
  final bool admin;

  @override
  Widget build(BuildContext context) {
    final pal = Paleta.of(context);
    final celular = estreito(context);

    final foto = _FotoPeca(p, lado: celular ? 72.0 : 92.0);
    final meta = _MetaPeca(p, admin: admin);
    final preco = _PrecoPeca(p);
    final Widget? controle = admin ? _ControlePeca(p) : null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: p.parada ? pal.bad : pal.line, width: 1.5),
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

class _FotoPeca extends StatelessWidget {
  const _FotoPeca(this.p, {required this.lado});
  final Peca p;
  final double lado;

  @override
  Widget build(BuildContext context) {
    final pal = Paleta.of(context);
    return ClipRRect(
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
  }
}

class _MetaPeca extends StatelessWidget {
  const _MetaPeca(this.p, {required this.admin});
  final Peca p;
  final bool admin;

  String _quando(int d) => switch (p.estado) {
        Estado.vendida => 'Vendida há ${dias(p.venda ?? DateTime.now())} dias',
        Estado.pendente => 'Enviada há ${diasTxt(d)}',
        _ => '${diasTxt(d)} em estoque',
      };

  @override
  Widget build(BuildContext context) {
    final pal = Paleta.of(context);
    final d = dias(p.entrada);
    final atrasada = p.parada;
    final pequeno = nunito(context, size: 14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        H3(p.nome),
        Text('${p.tipo} · ${p.marca ?? 'Sem marca'} · Tam. ${p.tam} · ${p.cat.join(', ')}',
            style: pequenoMudo(context)),
        if (admin) _Doador(p),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [Text('${_quando(d)} · ', style: pequeno), Etiqueta(p.estado)],
        ),
        if (atrasada)
          Text(
            'Tempo máximo de estoque excedido ($d de $kPrazoMax dias).',
            style: nunito(context, size: 14, peso: FontWeight.w800, cor: pal.bad),
          ),
        if (atrasada && admin) _AvisoAtraso(p),
      ],
    );
  }
}

class _Doador extends StatelessWidget {
  const _Doador(this.p);
  final Peca p;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final dono = loja.consById(p.cons);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Doador: ', style: nunito(context, size: 14)),
        LinkTexto(dono.nome, onTap: () => loja.ir(Tela.consig, perfil: dono.id)),
      ],
    );
  }
}

class _AvisoAtraso extends StatelessWidget {
  const _AvisoAtraso(this.p);
  final Peca p;

  String _textoAviso(DateTime avisadoEm) {
    final por = p.avisadoPor == null ? '' : ' por ${p.avisadoPor}';
    return 'Aviso preparado em ${DateFormat('dd/MM/yyyy').format(avisadoEm)}$por';
  }

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final avisadoEm = p.avisadoEm;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 4,
      children: [
        LinkTexto(
          avisadoEm == null ? 'Avisar por e-mail' : 'Avisar de novo',
          onTap: () => loja.avisarPorEmail(p),
        ),
        if (avisadoEm != null) Text(_textoAviso(avisadoEm), style: pequenoMudo(context)),
      ],
    );
  }
}

class _PrecoPeca extends StatelessWidget {
  const _PrecoPeca(this.p);
  final Peca p;

  @override
  Widget build(BuildContext context) {
    return Text(p.valor > 0 ? brl(p.valor) : 'Valor a definir', style: fredoka(context, 20));
  }
}

class _ControlePeca extends StatelessWidget {
  const _ControlePeca(this.p);
  final Peca p;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        p.estado == Estado.pendente
            ? Botao('Aprovar', sm: true, onPressed: () => loja.aprovar(p))
            : SeletorEstado(p),
        MenuPeca(p),
      ],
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

class MenuPeca extends StatelessWidget {
  const MenuPeca(this.p, {super.key});
  final Peca p;

  Future<void> _escolher(BuildContext context, String acao) async {
    final loja = LojaScope.read(context);
    if (acao == 'editar') {
      await abrirPagina<void>(context, TelaCadastro(admin: true, peca: p));
      return;
    }
    final ok = await confirmar(
      context,
      titulo: 'Excluir peça?',
      mensagem: '“${p.nome}” será apagada do estoque. Essa ação não pode ser desfeita, '
          'mas fica registrada no histórico.',
    );
    if (ok) await loja.excluirPeca(p);
  }

  @override
  Widget build(BuildContext context) {
    final pal = Paleta.of(context);
    return PopupMenuButton<String>(
      tooltip: 'Mais ações',
      icon: Icon(Icons.more_vert_rounded, color: pal.ink),
      color: pal.bg,
      onSelected: (acao) => _escolher(context, acao),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'editar',
          child: Row(spacing: 10, children: [
            Icon(Icons.edit_outlined, size: 20, color: pal.ink),
            Text('Editar', style: nunito(context, peso: FontWeight.w700)),
          ]),
        ),
        PopupMenuItem(
          value: 'excluir',
          child: Row(spacing: 10, children: [
            Icon(Icons.delete_outline_rounded, size: 20, color: pal.bad),
            Text('Excluir', style: nunito(context, peso: FontWeight.w700, cor: pal.bad)),
          ]),
        ),
      ],
    );
  }
}