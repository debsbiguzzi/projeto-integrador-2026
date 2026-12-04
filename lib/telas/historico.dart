import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../componentes/comuns.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';

class TelaHistorico extends StatefulWidget {
  const TelaHistorico({super.key});

  @override
  State<TelaHistorico> createState() => _TelaHistoricoState();
}

class _TelaHistoricoState extends State<TelaHistorico> {
  static final _data = DateFormat('dd/MM/yyyy HH:mm');
  CategoriaHist? _categoria;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final p = Paleta.of(context);
    final lista = loja.historico.where((r) => _categoria == null || r.categoria == _categoria).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        topo(
          context,
          'Histórico',
          sub: 'Quem fez cada alteração e quando. Mostra as 200 ações mais recentes. '
              'Os registros não podem ser editados nem apagados.',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pilula(rotulo: 'Todos', ativo: _categoria == null, onTap: () => setState(() => _categoria = null)),
              for (final c in CategoriaHist.values)
                Pilula(
                  rotulo: c.label,
                  contagem: loja.historico.where((r) => r.categoria == c).length,
                  ativo: _categoria == c,
                  onTap: () => setState(() => _categoria = c),
                ),
            ],
          ),
        ),
        if (loja.erroHistorico != null)
          Vazio(loja.erroHistorico!)
        else if (lista.isEmpty)
          const Vazio('Nenhuma ação registrada.')
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final r in lista)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(r.descricao, style: nunito(context, peso: FontWeight.w700)),
                      Text(
                        '${r.email} · ${r.quando == null ? 'agora mesmo' : _data.format(r.quando!)} · ${r.categoria.label}',
                        style: pequenoMudo(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
