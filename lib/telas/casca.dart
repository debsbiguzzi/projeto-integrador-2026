import 'package:material_ui/material_ui.dart';

import '../componentes/logo.dart';
import '../core/regras.dart';
import '../core/tema.dart';
import '../estado/loja.dart';
import '../modelos/modelos.dart';
import 'cadastro.dart';
import 'consignantes.dart';
import 'estoque.dart';
import 'financeiro.dart';
import 'historico.dart';
import 'perfil_consignante.dart';
import 'visao_geral.dart';

class Casca extends StatelessWidget {
  const Casca({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final itens = loja.me!.papel == Papel.admin ? navAdmin : navCliente;
    // A chave faz a rolagem voltar ao topo ao trocar de tela (window.scrollTo).
    final conteudo = Conteudo(key: ValueKey('${loja.tela}|${loja.perfil}'));
    if (estreito(context)) {
      return Scaffold(
        body: SafeArea(bottom: false, child: conteudo),
        bottomNavigationBar: BarraInferior(itens: itens),
      );
    }
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [BarraLateral(itens: itens), Expanded(child: conteudo)],
      ),
    );
  }
}

class BarraLateral extends StatelessWidget {
  const BarraLateral({super.key, required this.itens});
  final List<Tela> itens;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final p = Paleta.of(context);
    return Container(
      width: 240,
      color: p.nav,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(6, 0, 6, 18),
              child: Align(alignment: Alignment.centerLeft, child: Logo()),
            ),
            for (final t in itens)
              BotaoNav(
                icone: t.icone,
                rotulo: t.label,
                ativo: loja.tela == t,
                onTap: () => loja.ir(t, filtro: Filtro.todos),
              ),
            const Spacer(),
            Opacity(
              opacity: .85,
              child: BotaoNav(icone: Icons.logout_rounded, rotulo: 'Sair', onTap: loja.sair),
            ),
          ],
        ),
      ),
    );
  }
}

class BarraInferior extends StatelessWidget {
  const BarraInferior({super.key, required this.itens});
  final List<Tela> itens;

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    return Material(
      color: Paleta.of(context).nav,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (final t in itens)
                Expanded(
                  child: BotaoNav(
                    compacto: true,
                    icone: t.icone,
                    rotulo: t.label,
                    ativo: loja.tela == t,
                    onTap: () => loja.ir(t, filtro: Filtro.todos),
                  ),
                ),
              Expanded(
                child: Opacity(
                  opacity: .85,
                  child: BotaoNav(
                    compacto: true,
                    mostrarRotulo: false,
                    icone: Icons.logout_rounded,
                    rotulo: 'Sair',
                    onTap: loja.sair,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BotaoNav extends StatelessWidget {
  const BotaoNav({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.onTap,
    this.ativo = false,
    this.compacto = false,
    this.mostrarRotulo = true,
  });

  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;
  final bool ativo, compacto, mostrarRotulo;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.of(context);
    final cor = ativo ? p.pri : p.navInk;
    final raio = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: ativo,
      label: rotulo,
      excludeSemantics: true,
      child: Material(
        color: ativo ? p.bg : Colors.transparent,
        borderRadius: raio,
        child: InkWell(
          borderRadius: raio,
          onTap: onTap,
          child: Padding(
            padding: compacto
                ? const EdgeInsets.symmetric(horizontal: 4, vertical: 4)
                : const EdgeInsets.symmetric(horizontal: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: compacto
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 2,
                      children: [
                        Icon(icone, size: 22, color: cor),
                        if (mostrarRotulo)
                          Text(rotulo,
                              textAlign: TextAlign.center,
                              style: nunito(context, size: 11, peso: FontWeight.w700, cor: cor)),
                      ],
                    )
                  : Row(
                      children: [
                        Icon(icone, size: 22, color: cor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(rotulo, style: nunito(context, peso: FontWeight.w700, cor: cor)),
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

class Conteudo extends StatelessWidget {
  const Conteudo({super.key});

  @override
  Widget build(BuildContext context) {
    final loja = LojaScope.of(context);
    final pad = (MediaQuery.sizeOf(context).width * 0.03).clamp(18.0, 36.0);
    final Widget tela = switch (loja.tela) {
      Tela.geral => const TelaVisaoGeral(),
      Tela.estoque => const TelaEstoque(),
      Tela.cadastro => const TelaCadastro(admin: true),
      Tela.ccad => const TelaCadastro(admin: false),
      Tela.consig => loja.perfil != null
          ? TelaPerfilConsignante(consignante: loja.consById(loja.perfil!))
          : const TelaConsignantes(),
      Tela.fin => const TelaFinanceiro(),
      Tela.historico => const TelaHistorico(),
      Tela.perfil => TelaPerfilConsignante(consignante: loja.consById(loja.me!.id), proprio: true),
    };
    return ListView(
      padding: EdgeInsets.all(pad),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: tela,
          ),
        ),
      ],
    );
  }
}
