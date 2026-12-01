import 'package:flutter/material.dart';

import '../core/regras.dart';
import '../modelos/dados_ficticios.dart';
import '../modelos/modelos.dart';

final mensageiro = GlobalKey<ScaffoldMessengerState>();

class Loja extends ChangeNotifier {
  Loja() : pecas = pecasIniciais() {
    _nid = pecas.length + 1;
  }

  final List<Usuario> usuarios = usuariosIniciais;
  final List<Consignante> consignantes = consignantesIniciais;
  final List<Peca> pecas;
  late int _nid;

  Usuario? me;
  Tela tela = Tela.geral;
  Filtro filtro = Filtro.todos;
  String? perfil;
  bool finRepasses = false;

  int proximoId() => _nid++;

  Consignante consById(String id) => consignantes.firstWhere((c) => c.id == id);

  List<Peca> get repasses => pecas
      .where((p) => p.estado == Estado.vendida && !p.pago && consById(p.cons).modo == Modo.consignacao)
      .toList();

  List<Peca> get vendas30 {
    final limite = ago(30);
    return pecas
        .where((p) => p.estado == Estado.vendida && p.venda != null && p.venda!.isAfter(limite))
        .toList();
  }

  double comissaoDe(Consignante c) => c.modo != Modo.consignacao
      ? 0
      : somaComissao(pecas.where((p) => p.cons == c.id && p.estado == Estado.vendida));

  bool entrar(String email, String senha) {
    final e = email.trim().toLowerCase();
    Usuario? u;
    for (final x in usuarios) {
      if (x.email == e && x.senha == senha) u = x;
    }
    if (u == null) return false;
    me = u;
    tela = u.papel == Papel.admin ? Tela.geral : Tela.perfil;
    filtro = Filtro.todos;
    perfil = null;
    finRepasses = false;
    notifyListeners();
    return true;
  }

  void sair() {
    me = null;
    notifyListeners();
  }

  void ir(Tela t, {Filtro? filtro, String? perfil, bool fin = false}) {
    tela = t;
    if (filtro != null) this.filtro = filtro;
    this.perfil = perfil;
    finRepasses = fin;
    notifyListeners();
  }

  void escolherFiltro(Filtro f) {
    filtro = f;
    notifyListeners();
  }

  void alternarRepasses() {
    finRepasses = !finRepasses;
    notifyListeners();
  }

  void mudarEstado(Peca p, Estado e) {
    p.estado = e;
    p.venda = e == Estado.vendida ? DateTime.now() : null;
    if (tela == Tela.estoque && filtro != Filtro.todos) {
      filtro = switch (e) {
        Estado.disponivel => Filtro.disponiveis,
        Estado.reservada => Filtro.reservadas,
        Estado.vendida => Filtro.vendidas,
        Estado.pendente => Filtro.pendentes,
      };
    }
    toast('“${p.nome}” agora está ${e.label.toLowerCase()}.');
    notifyListeners();
  }

  void aprovar(Peca p) {
    p.estado = Estado.disponivel;
    p.entrada = DateTime.now();
    toast('Peça aprovada e incluída no estoque.');
    notifyListeners();
  }

  void pagar(Peca p) {
    p.pago = true;
    toast('Repasse marcado como pago.');
    notifyListeners();
  }

  void adicionar(Peca p) {
    pecas.insert(0, p);
    notifyListeners();
  }

  void toast(String m) {
    final st = mensageiro.currentState;
    if (st == null) return;
    st
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(m), duration: const Duration(milliseconds: 2600)));
  }
}

class LojaScope extends InheritedNotifier<Loja> {
  const LojaScope({super.key, required Loja loja, required super.child}) : super(notifier: loja);

  static Loja of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<LojaScope>()!.notifier!;

  static Loja read(BuildContext c) => c.getInheritedWidgetOfExactType<LojaScope>()!.notifier!;
}
