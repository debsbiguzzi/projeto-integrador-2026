import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../componentes/peca_card.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaEstoque extends StatelessWidget {
  const TelaEstoque({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final lista = loja.pecas.where(loja.filtro.aceita).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      topo(
        context,
        'Estoque',
        sub: '✔ disponível · R reservada · × vendida. Ao mudar o estado, a peça passa para o filtro correspondente.',
        acao: Botao('+ Cadastrar peça', onPressed: () => loja.ir(Tela.cadastro)),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in Filtro.values)
              Pilula(
                rotulo: f.label,
                contagem: loja.pecas.where(f.aceita).length,
                ativo: loja.filtro == f,
                onTap: () => loja.escolherFiltro(f),
              ),
          ],
        ),
      ),
      if (lista.isEmpty)
        const Vazio('Nenhuma peça neste filtro.')
      else
        Lista([for (final p in lista) PecaCard(p, admin: true)]),
    ]);
  }
}
