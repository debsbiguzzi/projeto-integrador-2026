import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaFinanceiro extends StatelessWidget {
  const TelaFinanceiro({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final p = Paleta.of(context);
    final rp = loja.repasses;
    final v = loja.vendas30;
    // Vendas por dia: índice 0 = há 29 dias … índice 29 = hoje.
    final porDia = List<double>.generate(
      30,
      (i) => soma(v.where((x) => dias(x.venda!) == 29 - i)),
    );
    final maior = porDia.fold<double>(0, math.max);
    final escala = math.max(maior, 1.0);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      topo(context, 'Financeiro'),
      Grade(minimo: 200, gap: 14, children: [
        Kpi(
          cor: KpiCor.b,
          rotulo: 'Repasses a pagar',
          valor: brl(somaComissao(rp)),
          nota: 'Clique para ver a lista',
          onTap: loja.alternarRepasses,
        ),
        Kpi(cor: KpiCor.a, rotulo: 'Vendas nos últimos 30 dias', valor: brl(soma(v)), nota: '${v.length} peças'),
      ]),
      if (loja.finRepasses)
        Painel(children: [
          const H2('Itens a pagar'),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: Text('Repasse de ${(kComissao * 100).round()}% do valor de venda ao consignante.',
                style: pequenoMudo(context)),
          ),
          if (rp.isEmpty)
            const Vazio('Nenhum repasse pendente.')
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final x in rp)
                  Container(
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
                          children: [
                            Text(x.nome, style: nunito(context, peso: FontWeight.w800)),
                            Text('${loja.consById(x.cons).nome} · vendida há ${dias(x.venda!)} dias',
                                style: pequenoMudo(context)),
                          ],
                        ),
                        Text(brl(x.valor * kComissao), style: fredoka(context, 17)),
                        Botao('Marcar como pago', sm: true, onPressed: () => loja.pagar(x)),
                      ],
                    ),
                  ),
              ],
            ),
        ]),
      Painel(children: [
        const H2('Vendas por dia'),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('Últimos 30 dias, maior dia ${brl(maior)}.', style: pequenoMudo(context)),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 140,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 30; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Tooltip(
                      message: 'há ${29 - i} dias: ${brl(porDia[i])}',
                      child: Container(
                        height: math.max(2.0, porDia[i] / escala * 140),
                        decoration: BoxDecoration(
                          color: p.pri,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ]),
    ]);
  }
}
