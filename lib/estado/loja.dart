import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/regras.dart';
import '../modelos/dados_ficticios.dart';
import '../modelos/modelos.dart';

final mensageiro = GlobalKey<ScaffoldMessengerState>();

// Códigos do Firebase Auth e mensagem usados em mais de um método.
const _erroEmailInvalido = 'invalid-email';
const _erroMuitasTentativas = 'too-many-requests';
const _msgMuitasTentativas = 'Muitas tentativas. Aguarde alguns minutos e tente de novo.';

class Loja extends ChangeNotifier {
  Loja() {
    _authSub = _auth.authStateChanges().listen(_trocouUsuario);
  }

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _usuariosCol => _db.collection('usuarios');
  CollectionReference<Map<String, dynamic>> get _consCol => _db.collection('consignantes');
  CollectionReference<Map<String, dynamic>> get _pecasCol => _db.collection('pecas');
  CollectionReference<Map<String, dynamic>> get _histCol => _db.collection('historico');
  CollectionReference<Map<String, dynamic>> get _solCol => _db.collection('solicitacoes');
  StreamSubscription<User?>? _authSub;
  final List<StreamSubscription> _subs = [];
  int _sessao = 0;

  List<Consignante> consignantes = [];
  List<Peca> pecas = [];
  List<RegistroHistorico> historico = [];
  List<Solicitacao> solicitacoes = [];
  Solicitacao? minhaSolicitacao;

  Usuario? me;
  bool carregando = false;
  bool precisaVerificarEmail = false;
  String? erro;
  String? erroHistorico;
  Tela tela = Tela.geral;
  Filtro filtro = Filtro.todos;
  String? perfil;
  bool finRepasses = false;

  bool get vazia => consignantes.isEmpty && pecas.isEmpty;
  bool get admin => me?.papel == Papel.admin;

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

  Future<String?> entrar(String email, String senha) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim().toLowerCase(), password: senha);
    } on FirebaseAuthException catch (e) {
      if (['invalid-credential', 'wrong-password', 'user-not-found', _erroEmailInvalido].contains(e.code)) {
        return 'E-mail ou senha incorretos.';
      }
      if (e.code == _erroMuitasTentativas) {
        return _msgMuitasTentativas;
      }
      return 'Não foi possível entrar (${e.code}).';
    }
    unawaited(_registrar(CategoriaHist.acesso, 'Entrou no sistema'));
    return null;
  }

  Future<String?> criarConta(
    String email,
    String senha, {
    required String nome,
    required String tel,
    required Modo modo,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: senha,
      );
      final u = cred.user;
      if (u != null) {
        try {
          await _solCol.doc(u.uid).set(_dadosSolicitacao(u.email ?? email, nome, tel, modo, verificado: false));
        } catch (_) {}
        await u.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'email-already-in-use' => 'Já existe uma conta com este e-mail. Tente entrar.',
        _erroEmailInvalido => 'E-mail inválido.',
        'weak-password' => 'Senha fraca. Use pelo menos 8 caracteres.',
        'operation-not-allowed' => 'O cadastro está desativado no momento. Fale com a loja.',
        _erroMuitasTentativas => _msgMuitasTentativas,
        _ => 'Não foi possível criar a conta (${e.code}).',
      };
    }
    unawaited(_registrar(
      CategoriaHist.acesso,
      'Criou a conta e aceitou a Política de Privacidade (versão $kVersaoPolitica)',
    ));
    return null;
  }

  Future<String?> redefinirSenha(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on FirebaseAuthException catch (e) {
      if (e.code == _erroEmailInvalido) return 'E-mail inválido.';
      if (e.code == _erroMuitasTentativas) return _msgMuitasTentativas;
      if (e.code == 'network-request-failed') return 'Sem conexão com a internet. Tente de novo.';
    }
    return null;
  }

  Future<void> reenviarVerificacao() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      toast('Enviamos um novo link para ${me?.email}.');
    } on FirebaseAuthException catch (e) {
      toast(e.code == _erroMuitasTentativas
          ? 'Aguarde alguns minutos antes de pedir outro link.'
          : 'Não foi possível enviar o e-mail (${e.code}).');
    }
  }

  Future<void> jaConfirmei() async {
    try {
      await _auth.currentUser?.reload();
      final u = _auth.currentUser;
      if (u == null) return;
      if (!u.emailVerified) {
        toast('Seu e-mail ainda não foi confirmado. Abra o link que enviamos.');
        return;
      }
      await u.getIdToken(true);
      _trocouUsuario(u);
    } on FirebaseAuthException catch (e) {
      toast('Não foi possível verificar (${e.code}).');
    }
  }

  Map<String, dynamic> _dadosSolicitacao(
    String email,
    String nome,
    String tel,
    Modo modo, {
    required bool verificado,
  }) =>
      {
        'nome': nome.trim(),
        'email': email.trim().toLowerCase(),
        'tel': tel.trim(),
        'modo': modo.label,
        'verificado': verificado,
        'aceitePrivacidade': true,
        'versaoPolitica': kVersaoPolitica,
        'aceiteEm': FieldValue.serverTimestamp(),
      };

  Future<bool> enviarSolicitacao({required String nome, required String tel, required Modo modo}) {
    final u = _auth.currentUser;
    if (u == null) return Future.value(false);
    return _gravarComHistorico(
      (lote) => lote.set(
        _solCol.doc(u.uid),
        _dadosSolicitacao(u.email ?? '', nome, tel, modo, verificado: u.emailVerified),
      ),
      CategoriaHist.acesso,
      'Pediu cadastro como consignante e aceitou a Política de Privacidade (versão $kVersaoPolitica)',
      'Pedido enviado! A loja vai analisar seus dados.',
    );
  }

  Future<void> _marcarSolicitacaoVerificada(String uid) async {
    try {
      await _solCol.doc(uid).update({'verificado': true});
    } catch (_) {}
  }

  Future<bool> aprovarSolicitacao(Solicitacao s) {
    if (consignantes.any((c) => c.email == s.email)) {
      return _gravarComHistorico(
        (lote) => lote.delete(_solCol.doc(s.uid)),
        CategoriaHist.consignante,
        'Removeu a solicitação de ${s.nome} (${s.email}), que já era consignante',
        'Esse e-mail já era de uma consignante. A solicitação foi removida.',
      );
    }
    final nova = Consignante(id: '', nome: s.nome, email: s.email, tel: s.tel, modo: s.modo, credito: 0);
    return _gravarComHistorico(
      (lote) {
        lote.set(_consCol.doc(), {
          ...nova.toMap(),
          'uid': s.uid,
          'origem': 'autocadastro',
          'versaoPolitica': s.versaoPolitica,
          if (s.aceiteEm != null) 'aceitePrivacidadeEm': s.aceiteEm,
        });
        lote.delete(_solCol.doc(s.uid));
      },
      CategoriaHist.consignante,
      'Aprovou o cadastro de ${s.nome} (${s.email})',
      'Cadastro aprovado. ${s.nome} já pode usar o app.',
    );
  }

  Future<bool> recusarSolicitacao(Solicitacao s) => _gravarComHistorico(
        (lote) => lote.delete(_solCol.doc(s.uid)),
        CategoriaHist.consignante,
        'Recusou o cadastro de ${s.nome} (${s.email})',
        'Solicitação recusada.',
      );

  Future<void> _registrar(CategoriaHist categoria, String descricao) async {
    try {
      await _histCol.add(_hist(categoria, descricao));
    } catch (_) {}
  }

  void sair() => _auth.signOut();

  void _trocouUsuario(User? u) {
    final sessao = ++_sessao;
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    consignantes = [];
    pecas = [];
    historico = [];
    solicitacoes = [];
    minhaSolicitacao = null;
    erro = null;
    erroHistorico = null;
    precisaVerificarEmail = false;

    if (u == null) {
      me = null;
      carregando = false;
      notifyListeners();
      return;
    }

    final email = (u.email ?? '').toLowerCase();
    me = Usuario(id: u.uid, email: email, papel: Papel.cliente);
    carregando = true;
    notifyListeners();

    _usuariosCol.doc(u.uid).get().then((doc) {
      if (sessao != _sessao) return;
      final dados = doc.data();
      final admin = dados?['papel'] == 'admin';
      if (!admin && !u.emailVerified) {
        precisaVerificarEmail = true;
        carregando = false;
        notifyListeners();
        return;
      }
      _iniciarSessao(u, email, admin, dados?['nome'] as String?);
    }, onError: (Object e) {
      if (sessao != _sessao) return;
      _erroLeitura(e);
    });
  }

  // Controla o indicador de carregamento: só termina quando as três leituras chegam.
  bool _consOk = false;
  bool _pecasOk = false;
  bool _solOk = false;

  void _atualizarCarregando() {
    carregando = !(_consOk && _pecasOk && _solOk);
  }

  void _iniciarSessao(User u, String email, bool admin, String? nome) {
    me = Usuario(id: u.uid, email: email, papel: admin ? Papel.admin : Papel.cliente, nome: nome ?? email);
    tela = admin ? Tela.geral : Tela.perfil;
    filtro = Filtro.todos;
    perfil = null;
    finRepasses = false;
    _consOk = false;
    _pecasOk = false;
    _solOk = admin;
    notifyListeners();

    _ouvirConsignantes(email, admin);
    _ouvirPecas(email, admin);
    if (admin) {
      _ouvirSolicitacoesPendentes();
      _ouvirHistorico();
    } else {
      _ouvirMinhaSolicitacao(u);
    }
  }

  void _ouvirConsignantes(String email, bool admin) {
    final consulta = admin ? _consCol : _consCol.where('email', isEqualTo: email);
    _subs.add(consulta.snapshots().listen((snap) {
      consignantes = [for (final d in snap.docs) Consignante.fromMap(d.id, d.data())]
        ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
      if (!admin) _definirMeuPerfil(email);
      _consOk = true;
      _atualizarCarregando();
      notifyListeners();
    }, onError: _erroLeitura));
  }

  void _definirMeuPerfil(String email) {
    final eu = consignantes.isEmpty ? null : consignantes.first;
    me = Usuario(id: eu?.id ?? '', email: email, papel: Papel.cliente, nome: eu?.nome);
  }

  void _ouvirPecas(String email, bool admin) {
    final consulta = admin ? _pecasCol : _pecasCol.where('consEmail', isEqualTo: email);
    _subs.add(consulta.snapshots().listen((snap) {
      pecas = [for (final d in snap.docs) Peca.fromMap(d.id, d.data())]
        ..sort((a, b) => b.entrada.compareTo(a.entrada));
      _pecasOk = true;
      _atualizarCarregando();
      notifyListeners();
    }, onError: _erroLeitura));
  }

  void _ouvirMinhaSolicitacao(User u) {
    _subs.add(_solCol.doc(u.uid).snapshots().listen((doc) {
      final dados = doc.data();
      final sol = dados == null ? null : Solicitacao.fromMap(doc.id, dados);
      minhaSolicitacao = sol;
      if (sol != null && !sol.verificado && u.emailVerified) {
        unawaited(_marcarSolicitacaoVerificada(u.uid));
      }
      _solOk = true;
      _atualizarCarregando();
      notifyListeners();
    }, onError: _erroLeitura));
  }

  void _ouvirSolicitacoesPendentes() {
    _subs.add(_solCol.where('verificado', isEqualTo: true).snapshots().listen((snap) {
      solicitacoes = [for (final d in snap.docs) Solicitacao.fromMap(d.id, d.data())]
        ..sort((a, b) => (a.aceiteEm ?? DateTime.now()).compareTo(b.aceiteEm ?? DateTime.now()));
      notifyListeners();
    }, onError: (Object e) {
      solicitacoes = [];
      notifyListeners();
    }));
  }

  void _ouvirHistorico() {
    _subs.add(_histCol.orderBy('quando', descending: true).limit(200).snapshots().listen((snap) {
      historico = [for (final d in snap.docs) RegistroHistorico.fromMap(d.id, d.data())];
      erroHistorico = null;
      notifyListeners();
    }, onError: (Object e) {
      erroHistorico = 'Não foi possível carregar o histórico. Confira as regras do Firestore.\n$e';
      notifyListeners();
    }));
  }

  void _erroLeitura(Object e) {
    erro = 'Sem permissão para ler os dados. Confira as regras do Firestore.\n$e';
    carregando = false;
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

  Map<String, dynamic> _hist(CategoriaHist categoria, String descricao) => {
        'quando': FieldValue.serverTimestamp(),
        'uid': _auth.currentUser?.uid,
        'email': _auth.currentUser?.email ?? me?.email,
        'categoria': categoria.name,
        'descricao': descricao,
      };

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

  Future<bool> _gravarComHistorico(
    void Function(WriteBatch lote) alteracoes,
    CategoriaHist categoria,
    String descricao,
    String ok,
  ) {
    final lote = _db.batch();
    alteracoes(lote);
    lote.set(_histCol.doc(), _hist(categoria, descricao));
    return _gravar(lote.commit(), ok);
  }

  void mudarEstado(Peca p, Estado e) {
    if (p.estado == e) return;
    if (tela == Tela.estoque && filtro != Filtro.todos) {
      filtro = switch (e) {
        Estado.disponivel => Filtro.disponiveis,
        Estado.reservada => Filtro.reservadas,
        Estado.vendida => Filtro.vendidas,
        Estado.pendente => Filtro.pendentes,
      };
    }
    _gravarComHistorico(
      (lote) => lote.update(_pecasCol.doc(p.id), {
        'estado': e.name,
        'venda': e == Estado.vendida ? DateTime.now().millisecondsSinceEpoch : null,
      }),
      CategoriaHist.peca,
      'Mudou “${p.nome}” de ${p.estado.label} para ${e.label}',
      '“${p.nome}” agora está ${e.label.toLowerCase()}.',
    );
  }

  void aprovar(Peca p) {
    if (p.valor <= 0) {
      toast('Defina o valor de “${p.nome}” antes de aprovar (menu ⋮ → Editar).');
      return;
    }
    _gravarComHistorico(
      (lote) => lote.update(_pecasCol.doc(p.id), {
        'estado': Estado.disponivel.name,
        'entrada': DateTime.now().millisecondsSinceEpoch,
      }),
      CategoriaHist.peca,
      'Aprovou “${p.nome}”, enviada por ${consById(p.cons).nome}',
      'Peça aprovada e incluída no estoque.',
    );
  }

  void pagar(Peca p) {
    final dono = consById(p.cons);
    _gravarComHistorico(
      (lote) => lote.update(_pecasCol.doc(p.id), {
        'pago': true,
        'pagoEm': DateTime.now().millisecondsSinceEpoch,
        'pagoPor': me?.email,
      }),
      CategoriaHist.financeiro,
      'Marcou como pago o repasse de ${brl(p.valor * kComissao)} a ${dono.nome} (“${p.nome}”)',
      'Repasse marcado como pago.',
    );
  }

  Future<bool> adicionar(Peca p, String ok) {
    final dono = consById(p.cons);
    final descricao = admin
        ? 'Cadastrou “${p.nome}” (${brl(p.valor)}) de ${dono.nome}'
        : 'Enviou “${p.nome}” para aprovação';
    return _gravarComHistorico(
      (lote) => lote.set(_pecasCol.doc(), p.toMap(consEmail: dono.email)),
      CategoriaHist.peca,
      descricao,
      ok,
    );
  }

  Future<bool> editarPeca(Peca antes, Peca depois) {
    final mudancas = <String>[
      if (antes.nome != depois.nome) 'nome: “${antes.nome}” → “${depois.nome}”',
      if (antes.tipo != depois.tipo) 'tipo',
      if (antes.marca != depois.marca) 'marca',
      if (antes.tam != depois.tam) 'tamanho: ${antes.tam} → ${depois.tam}',
      if (!_mesmaLista(antes.cat, depois.cat)) 'categorias',
      if (antes.cons != depois.cons) 'consignante: ${consById(antes.cons).nome} → ${consById(depois.cons).nome}',
      if (antes.valor != depois.valor) 'valor: ${brl(antes.valor)} → ${brl(depois.valor)}',
      if (!_mesmaLista(antes.pub, depois.pub)) 'publicação',
      if (!identical(antes.foto, depois.foto)) 'foto',
    ];
    if (mudancas.isEmpty) {
      toast('Nenhuma alteração para salvar.');
      return Future.value(true);
    }
    final dados = depois.toMap(consEmail: consById(depois.cons).email)
      ..removeWhere((k, _) => const ['entrada', 'estado', 'venda', 'pago', 'avisadoEm', 'avisadoPor'].contains(k));
    return _gravarComHistorico(
      (lote) => lote.update(_pecasCol.doc(antes.id), dados),
      CategoriaHist.peca,
      'Editou “${antes.nome}” (${mudancas.join('; ')})',
      'Alterações salvas.',
    );
  }

  Future<void> avisarPorEmail(Peca p) async {
    final dono = consById(p.cons);
    if (dono.email.isEmpty) {
      toast('Essa consignante não tem e-mail cadastrado.');
      return;
    }
    final d = dias(p.entrada);
    final primeiroNome = dono.nome.split(' ').first;
    final assunto = 'Garimpinhos: “${p.nome}” passou do prazo de $kPrazoMax dias';
    final corpo = 'Olá, $primeiroNome!\n\n'
        'A peça “${p.nome}” (${p.tipo}, tam. ${p.tam}) está há $d dias na Garimpinhos '
        'e passou do prazo de $kPrazoMax dias em estoque.\n\n'
        'Você prefere retirar a peça, baixar o preço ou doar? É só responder este e-mail.\n\n'
        'Obrigada!\nEquipe Garimpinhos';
    final uri = Uri.parse(
      'mailto:${dono.email}?subject=${Uri.encodeComponent(assunto)}&body=${Uri.encodeComponent(corpo)}',
    );
    var abriu = false;
    try {
      abriu = await launchUrl(uri);
    } catch (_) {}
    if (!abriu) {
      toast('Não foi possível abrir o programa de e-mail deste computador.');
      return;
    }
    await _gravarComHistorico(
      (lote) => lote.update(_pecasCol.doc(p.id), {
        'avisadoEm': DateTime.now().millisecondsSinceEpoch,
        'avisadoPor': me?.email,
      }),
      CategoriaHist.peca,
      'Preparou e-mail de aviso para ${dono.nome} (${dono.email}) sobre “${p.nome}” ($d dias em estoque)',
      'E-mail de aviso aberto. Confira e envie no seu programa de e-mail.',
    );
  }

  Future<bool> excluirPeca(Peca p) => _gravarComHistorico(
        (lote) => lote.delete(_pecasCol.doc(p.id)),
        CategoriaHist.peca,
        'Excluiu “${p.nome}” (${p.estado.label}, ${brl(p.valor)}) de ${consById(p.cons).nome}',
        'Peça excluída.',
      );

  bool emailEmUso(String email, {String? excetoId}) =>
      consignantes.any((c) => c.email == email.trim().toLowerCase() && c.id != excetoId);

  Future<bool> salvarConsignante(Consignante? antes, Consignante depois) {
    if (antes == null) {
      return _gravarComHistorico(
        (lote) => lote.set(_consCol.doc(), depois.toMap()),
        CategoriaHist.consignante,
        'Cadastrou a consignante ${depois.nome} (${depois.email})',
        'Consignante cadastrada.',
      );
    }
    final mudancas = <String>[
      if (antes.nome != depois.nome) 'nome: ${antes.nome} → ${depois.nome}',
      if (antes.email != depois.email) 'e-mail: ${antes.email} → ${depois.email}',
      if (antes.tel != depois.tel) 'telefone',
      if (antes.modo != depois.modo) 'modo: ${antes.modo.label} → ${depois.modo.label}',
      if (antes.credito != depois.credito) 'crédito: ${brl(antes.credito)} → ${brl(depois.credito)}',
    ];
    if (mudancas.isEmpty) {
      toast('Nenhuma alteração para salvar.');
      return Future.value(true);
    }
    final trocouEmail = antes.email != depois.email;
    return _gravarComHistorico(
      (lote) {
        lote.update(_consCol.doc(antes.id), depois.toMap());
        if (trocouEmail) {
          for (final p in pecas.where((p) => p.cons == antes.id)) {
            lote.update(_pecasCol.doc(p.id), {'consEmail': depois.email});
          }
        }
      },
      CategoriaHist.consignante,
      'Editou a consignante ${antes.nome} (${mudancas.join('; ')})',
      'Alterações salvas.',
    );
  }

  Future<bool> excluirConsignante(Consignante c) {
    final qtd = pecas.where((p) => p.cons == c.id).length;
    if (qtd > 0) {
      toast('Não é possível excluir: ${c.nome} ainda tem ${qtd == 1 ? '1 peça' : '$qtd peças'} cadastradas.');
      return Future.value(false);
    }
    return _gravarComHistorico(
      (lote) => lote.delete(_consCol.doc(c.id)),
      CategoriaHist.consignante,
      'Excluiu a consignante ${c.nome} (${c.email})',
      'Consignante excluída.',
    );
  }

  Future<void> popularDemo() => _gravarComHistorico(
        (lote) {
          for (final c in consignantesIniciais) {
            lote.set(_consCol.doc(c.id), c.toMap());
          }
          final emails = {for (final c in consignantesIniciais) c.id: c.email};
          for (final p in pecasIniciais()) {
            lote.set(_pecasCol.doc(), p.toMap(consEmail: emails[p.cons]!));
          }
        },
        CategoriaHist.sistema,
        'Criou os dados de demonstração',
        'Dados de demonstração criados.',
      );

  void toast(String m) {
    final st = mensageiro.currentState;
    if (st == null) return;
    st
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(m), duration: const Duration(milliseconds: 3200)));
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

bool _mesmaLista(List<String> a, List<String> b) =>
    a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

class LojaScope extends InheritedNotifier<Loja> {
  const LojaScope({super.key, required Loja loja, required super.child}) : super(notifier: loja);

  static Loja of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<LojaScope>()!.notifier!;

  static Loja read(BuildContext c) => c.getInheritedWidgetOfExactType<LojaScope>()!.notifier!;
}