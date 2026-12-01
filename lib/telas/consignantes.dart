import 'package:flutter/material.dart';

import '../componentes/comuns.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaConsignantes extends StatelessWidget {
  const TelaConsignantes({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final p = Paleta.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      topo(context, 'Consignantes / clientes'),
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
