import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../componentes/comuns.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';
import 'form_consignante.dart';

class TelaConsignantes extends StatelessWidget {
  const TelaConsignantes({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final p = Paleta.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      topo(
        context,
        'Consignantes / clientes',
        acao: Botao('+ Nova consignante', onPressed: () => abrirPagina<void>(context, const TelaFormConsignante())),
      ),
      if (loja.solicitacoes.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Painel(children: [
            H2('Solicitações de cadastro (${loja.solicitacoes.length})'),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Text('Pessoas que criaram conta no app, confirmaram o e-mail e aceitaram a Política de Privacidade.',
                  style: pequenoMudo(context)),
            ),
            for (final s in loja.solicitacoes) _LinhaSolicitacao(s),
          ]),
        ),
      if (loja.consignantes.isEmpty) const Vazio('Nenhuma consignante cadastrada.'),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final k in loja.consignantes)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(14)),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  LinkTexto(k.nome, tamanho: 17, onTap: () => loja.ir(Tela.consig, perfil: k.id)),
                  Text('${loja.pecas.where((x) => x.cons == k.id).length} peças · ${k.modo.label}',
                      style: pequenoMudo(context)),
                  Text(k.modo == Modo.consignacao ? 'Comissão ${brl(loja.comissaoDe(k))}' : '—',
                      style: fredoka(context, 17)),
                ],
              ),
            ),
        ],
      ),
    ]);
  }
}

class _LinhaSolicitacao extends StatelessWidget {
  const _LinhaSolicitacao(this.s);
  final Solicitacao s;

  static final _data = DateFormat('dd/MM/yyyy HH:mm');

  Future<void> _recusar(BuildContext context, Loja loja) async {
    final ok = await confirmar(
      context,
      titulo: 'Recusar cadastro?',
      mensagem: 'A solicitação de ${s.nome} será apagada. A conta de login continua existindo, '
          'e a pessoa poderá enviar uma nova solicitação.',
      acao: 'Recusar',
    );
    if (ok) await loja.recusarSolicitacao(s);
  }

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final p = Paleta.of(context);
    final jaExiste = loja.emailEmUso(s.email);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(14)),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(s.nome, style: nunito(context, peso: FontWeight.w800)),
              Text('${s.email} · ${s.tel} · ${s.modo.label}', style: pequenoMudo(context)),
              Text(
                s.aceiteEm == null
                    ? 'Política v${s.versaoPolitica} aceita'
                    : 'Política v${s.versaoPolitica} aceita em ${_data.format(s.aceiteEm!)}',
                style: pequenoMudo(context),
              ),
              if (jaExiste)
                Text('Já existe uma consignante com este e-mail. Aprovar só remove a solicitação.',
                    style: nunito(context, size: 13, peso: FontWeight.w700, cor: p.warn)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Botao('Aprovar', sm: true, onPressed: () => loja.aprovarSolicitacao(s)),
              Botao('Recusar', sm: true, ghost: true, onPressed: () => _recusar(context, loja)),
            ],
          ),
        ],
      ),
    );
  }
}
