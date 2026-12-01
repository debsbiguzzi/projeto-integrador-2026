import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/regras.dart';
import '../modelos/dados_ficticios.dart';
import '../modelos/modelos.dart';

final mensageiro = GlobalKey<ScaffoldMessengerState>();

// tem que ser a mesma lista do firestore.rules
const admins = ['admin1@garimpinhos.com', 'admin2@garimpinhos.com'];

class Loja extends ChangeNotifier {
  Loja() {
    _authSub = _auth.authStateChanges().listen(_trocouUsuario);
  }

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _consCol => _db.collection('consignantes');
  CollectionReference<Map<String, dynamic>> get _pecasCol => _db.collection('pecas');
  StreamSubscription<User?>? _authSub;
  final List<StreamSubscription> _subs = [];

  // so para os botoes de conta demo na tela de login
  final List<Usuario> usuarios = usuariosIniciais;

  List<Consignante> consignantes = [];
  List<Peca> pecas = [];

  Usuario? me;
  bool carregando = false;
  String? erro;
  Tela tela = Tela.geral;
  Filtro filtro = Filtro.todos;
  String? perfil;
  bool finRepasses = false;

  bool get vazia => consignantes.isEmpty && pecas.isEmpty;

  Consignante consById(String id) => consignantes.firstWhere(
        (c) => c.id == id,
        orElse: () => Consignante(id: id, nome: '(consignante removido)', email: '', tel: '', modo: Modo.doacao, credito: 0),
      );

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

  // login

  Future<String?> entrar(String email, String senha) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim().toLowerCase(), password: senha);
      return null;
    } on FirebaseAuthException catch (e) {
      if (['invalid-credential', 'wrong-password', 'user-not-found', 'invalid-email'].contains(e.code)) {
        return 'E-mail ou senha incorretos.';
      }
      return 'Não foi possível entrar (${e.code}).';
    }
  }

  void sair() => _auth.signOut();

  void _trocouUsuario(User? u) {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    consignantes = [];
    pecas = [];
    erro = null;

    if (u == null) {
      me = null;
      carregando = false;
      notifyListeners();
      return;
    }

    final email = (u.email ?? '').toLowerCase();
    final admin = admins.contains(email);
    me = Usuario(
      id: u.uid,
      email: email,
      senha: '',
      papel: admin ? Papel.admin : Papel.cliente,
      nome: admin ? 'Admin ${admins.indexOf(email) + 1}' : null,
    );
    tela = admin ? Tela.geral : Tela.perfil;
    filtro = Filtro.todos;
    perfil = null;
    finRepasses = false;
    carregando = true;
    notifyListeners();

    // admin escuta tudo, cliente so o que e dele (as regras do firestore exigem esse filtro)
    final qCons = admin ? _consCol : _consCol.where('email', isEqualTo: email);
    final qPecas = admin ? _pecasCol : _pecasCol.where('consEmail', isEqualTo: email);
    var consOk = false, pecasOk = false;

    _subs.add(qCons.snapshots().listen((snap) {
      consignantes = [for (final d in snap.docs) Consignante.fromMap(d.id, d.data())];
      if (!admin) {
        final eu = consignantes.isEmpty ? null : consignantes.first;
        me = Usuario(id: eu?.id ?? '', email: email, senha: '', papel: Papel.cliente, nome: eu?.nome);
      }
      consOk = true;
      carregando = !(consOk && pecasOk);
      notifyListeners();
    }, onError: _erroLeitura));

    _subs.add(qPecas.snapshots().listen((snap) {
      pecas = [for (final d in snap.docs) Peca.fromMap(d.id, d.data())]
        ..sort((a, b) => b.entrada.compareTo(a.entrada));
      pecasOk = true;
      carregando = !(consOk && pecasOk);
      notifyListeners();
    }, onError: _erroLeitura));
  }

  void _erroLeitura(Object e) {
    erro = 'Sem permissão para ler os dados. Confira as regras do Firestore.\n$e';
    carregando = false;
    notifyListeners();
  }

  // navegacao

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

  // escrita no firestore (a tela atualiza sozinha pelo snapshot)

  Future<bool> _gravar(Future<void> acao, String ok) async {
    try {
      await acao;
      toast(ok);
      return true;
    } catch (e) {
      toast('Erro ao salvar: $e');
      return false;
    }
  }

  void mudarEstado(Peca p, Estado e) {
    if (tela == Tela.estoque && filtro != Filtro.todos) {
      filtro = switch (e) {
        Estado.disponivel => Filtro.disponiveis,
        Estado.reservada => Filtro.reservadas,
        Estado.vendida => Filtro.vendidas,
        Estado.pendente => Filtro.pendentes,
      };
    }
    _gravar(
      _pecasCol.doc(p.id).update({
        'estado': e.name,
        'venda': e == Estado.vendida ? DateTime.now().millisecondsSinceEpoch : null,
      }),
      '“${p.nome}” agora está ${e.label.toLowerCase()}.',
    );
  }

  void aprovar(Peca p) => _gravar(
        _pecasCol.doc(p.id).update({'estado': Estado.disponivel.name, 'entrada': DateTime.now().millisecondsSinceEpoch}),
        'Peça aprovada e incluída no estoque.',
      );

  void pagar(Peca p) => _gravar(_pecasCol.doc(p.id).update({'pago': true}), 'Repasse marcado como pago.');

  Future<bool> adicionar(Peca p, String ok) =>
      _gravar(_pecasCol.add(p.toMap(consEmail: consById(p.cons).email)), ok);

  Future<void> popularDemo() {
    final lote = _db.batch();
    for (final c in consignantesIniciais) {
      lote.set(_consCol.doc(c.id), c.toMap());
    }
    final emails = {for (final c in consignantesIniciais) c.id: c.email};
    for (final p in pecasIniciais()) {
      lote.set(_pecasCol.doc(), p.toMap(consEmail: emails[p.cons]!));
    }
    return _gravar(lote.commit(), 'Dados de demonstração criados.');
  }

  void toast(String m) {
    final st = mensageiro.currentState;
    if (st == null) return;
    st
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(m), duration: const Duration(milliseconds: 2600)));
  }

  @override
  void dispose() {
    _authSub?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

class LojaScope extends InheritedNotifier<Loja> {
  const LojaScope({super.key, required Loja loja, required super.child}) : super(notifier: loja);

  static Loja of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<LojaScope>()!.notifier!;

  static Loja read(BuildContext c) => c.getInheritedWidgetOfExactType<LojaScope>()!.notifier!;
}
