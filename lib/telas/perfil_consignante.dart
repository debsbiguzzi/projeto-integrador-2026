import 'package:material_ui/material_ui.dart';

import '../componentes/comuns.dart';
import '../componentes/peca_card.dart';
import '../core/regras.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';
import 'form_consignante.dart';

class TelaPerfilConsignante extends StatelessWidget {
  const TelaPerfilConsignante({super.key, required this.consignante, this.proprio = false});

  final Consignante consignante;
  final bool proprio;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final k = consignante;
    final ps = loja.pecas.where((p) => p.cons == k.id).toList();
    final pendentes = ps.where((p) => p.estado == Estado.pendente).toList();
    final visiveis = proprio ? ps.where((p) => p.estado != Estado.pendente).toList() : ps;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!proprio)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Botao('← Voltar', sm: true, ghost: true, onPressed: () => loja.ir(Tela.consig)),
              Botao(
                'Editar',
                sm: true,
                ghost: true,
                onPressed: () => abrirPagina<void>(context, TelaFormConsignante(consignante: k)),
              ),
              Botao('Excluir', sm: true, ghost: true, onPressed: () => _excluir(context, loja, k)),
            ],
          ),
        ),
      H1(k.nome),
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 22),
        child: Grade(minimo: 160, gap: 12, children: [
          Info('E-mail', k.email),
          Info('Telefone', k.tel),
          Info('Crédito na loja', brl(k.credito)),
          Info('Total de comissão', k.modo == Modo.consignacao ? brl(loja.comissaoDe(k)) : 'Não se aplica'),
        ]),
      ),
      if (proprio) ...[
        const H2('Em solicitação'),
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 22),
          child: pendentes.isEmpty
              ? const Vazio('Nenhuma peça aguardando aprovação.')
              : Lista([for (final p in pendentes) PecaCard(p, admin: false)]),
        ),
        const H2('Minhas peças'),
      ] else
        H2('Peças (${ps.length})'),
      const SizedBox(height: 10),
      if (visiveis.isEmpty)
        const Vazio('Nenhuma peça.')
      else
        Lista([for (final p in visiveis) PecaCard(p, admin: !proprio)]),
    ]);
  }

  Future<void> _excluir(BuildContext context, Loja loja, Consignante k) async {
    if (loja.pecas.any((p) => p.cons == k.id)) {
      await loja.excluirConsignante(k);
      return;
    }
    final ok = await confirmar(
      context,
      titulo: 'Excluir consignante?',
      mensagem: '${k.nome} será apagada do sistema. Essa ação não pode ser desfeita, '
          'mas fica registrada no histórico.',
    );
    if (ok && await loja.excluirConsignante(k)) loja.ir(Tela.consig);
  }
}
