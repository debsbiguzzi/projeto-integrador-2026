import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaVisaoGeral extends StatelessWidget {
  const TelaVisaoGeral({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final est = loja.pecas.where((p) => p.emEstoque).toList();
    final rp = loja.repasses;
    final v = loja.vendas30;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      topo(context, 'Olá, ${loja.me!.nome ?? ''}', sub: 'Visão geral da loja hoje.', subGrande: true),
      if (loja.vazia)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Painel(children: [
            const H3('Banco de dados vazio'),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 10),
              child: Text('Crie os consignantes e peças de exemplo (dados fictícios) para testar.',
                  style: pequenoMudo(context)),
            ),
            Botao('Popular dados de demonstração', sm: true, onPressed: loja.popularDemo),
          ]),
        ),
      Grade(minimo: 200, gap: 14, children: [
        Kpi(
          cor: KpiCor.a,
          rotulo: 'Estoque',
          valor: '${est.length} peças',
          nota: '${brl(soma(est))} em peças',
          onTap: () => loja.ir(Tela.estoque, filtro: Filtro.todos),
        ),
        Kpi(
          cor: KpiCor.c,
          rotulo: 'Peças paradas',
          valor: '${loja.pecas.where((p) => p.parada).length}',
          nota: 'Mais de $kPrazoMax dias em estoque',
          onTap: () => loja.ir(Tela.estoque, filtro: Filtro.paradas),
        ),
        Kpi(
          cor: KpiCor.b,
          rotulo: 'Repasses a pagar',
          valor: brl(somaComissao(rp)),
          nota: '${rp.length} peças vendidas',
          onTap: () => loja.ir(Tela.fin, fin: true),
        ),
        Kpi(
          rotulo: 'Vendas nos últimos 30 dias',
          valor: brl(soma(v)),
          nota: '${v.length} peças vendidas',
          onTap: () => loja.ir(Tela.fin),
        ),
      ]),
      if (loja.solicitacoes.isNotEmpty)
        Painel(children: [
          H3('Cadastros aguardando aprovação (${loja.solicitacoes.length})'),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Text('Novas consignantes que criaram conta pelo app.', style: pequenoMudo(context)),
          ),
          Botao('Ver solicitações', sm: true, onPressed: () => loja.ir(Tela.consig)),
        ]),
      if (loja.pecas.any((p) => p.estado == Estado.pendente))
        Painel(children: [
          const H3('Peças aguardando aprovação'),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Text('Cadastradas por clientes.', style: pequenoMudo(context)),
          ),
          Botao('Ver pendentes', sm: true, onPressed: () => loja.ir(Tela.estoque, filtro: Filtro.pendentes)),
        ]),
    ]);
  }
}
