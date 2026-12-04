import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../core/regras.dart';

enum Papel { admin, cliente }

class Usuario {
  const Usuario({required this.id, required this.email, required this.papel, this.nome});
  final String id, email;
  final Papel papel;
  final String? nome;
}

enum Modo {
  consignacao('consignação'),
  doacao('doação');

  const Modo(this.label);
  final String label;
}

class Consignante {
  const Consignante({
    required this.id,
    required this.nome,
    required this.email,
    required this.tel,
    required this.modo,
    required this.credito,
  });
  final String id, nome, email, tel;
  final Modo modo;
  final double credito;

  factory Consignante.fromMap(String id, Map<String, dynamic> m) => Consignante(
        id: id,
        nome: m['nome'] ?? '',
        email: m['email'] ?? '',
        tel: m['tel'] ?? '',
        modo: Modo.values.firstWhere((x) => x.label == m['modo'], orElse: () => Modo.consignacao),
        credito: (m['credito'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toMap() =>
      {'nome': nome, 'email': email, 'tel': tel, 'modo': modo.label, 'credito': credito};
}

enum Estado {
  disponivel('Disponível'),
  reservada('Reservada'),
  vendida('Vendida'),
  pendente('Pendente');

  const Estado(this.label);
  final String label;
}

class Peca {
  Peca({
    required this.id,
    required this.nome,
    required this.tipo,
    this.marca,
    required this.tam,
    required this.cat,
    required this.cons,
    required this.entrada,
    required this.valor,
    required this.estado,
    this.venda,
    this.pub = const [],
    this.foto,
    this.pago = false,
    this.avisadoEm,
    this.avisadoPor,
  });

  final String id;
  final String nome, tipo, tam, cons;
  final String? marca;
  final List<String> cat;
  final double valor;
  final List<String> pub;
  final Uint8List? foto;
  DateTime entrada;
  Estado estado;
  DateTime? venda;
  bool pago;
  final DateTime? avisadoEm;
  final String? avisadoPor;

  factory Peca.fromMap(String id, Map<String, dynamic> m) => Peca(
        id: id,
        nome: m['nome'] ?? '',
        tipo: m['tipo'] ?? '',
        marca: m['marca'],
        tam: m['tam'] ?? '',
        cat: List<String>.from(m['cat'] ?? const []),
        cons: m['cons'] ?? '',
        entrada: _data(m['entrada']) ?? DateTime.now(),
        valor: (m['valor'] ?? 0).toDouble(),
        estado: Estado.values.firstWhere((e) => e.name == m['estado'], orElse: () => Estado.pendente),
        venda: _data(m['venda']),
        pub: List<String>.from(m['pub'] ?? const []),
        foto: m['foto'] is String ? UriData.parse(m['foto']).contentAsBytes() : null,
        pago: m['pago'] ?? false,
        avisadoEm: _data(m['avisadoEm']),
        avisadoPor: m['avisadoPor'],
      );

  Map<String, dynamic> toMap({required String consEmail}) => {
        'nome': nome,
        'tipo': tipo,
        'marca': marca,
        'tam': tam,
        'cat': cat,
        'cons': cons,
        'consEmail': consEmail,
        'entrada': entrada.millisecondsSinceEpoch,
        'valor': valor,
        'estado': estado.name,
        'venda': venda?.millisecondsSinceEpoch,
        'pub': pub,
        'foto': foto == null ? null : _dataUrl(foto!),
        'pago': pago,
      };

  bool get emEstoque => estado != Estado.vendida && estado != Estado.pendente;
  bool get parada => emEstoque && dias(entrada) > kPrazoMax;
}

DateTime? _data(dynamic v) => v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;

String _dataUrl(Uint8List b) {
  final png = b.length > 4 && b[0] == 0x89 && b[1] == 0x50;
  return 'data:image/${png ? 'png' : 'jpeg'};base64,${base64Encode(b)}';
}

double soma(Iterable<Peca> ps) => ps.fold(0.0, (s, p) => s + p.valor);
double somaComissao(Iterable<Peca> ps) => soma(ps) * kComissao;

enum Filtro {
  todos('Todos'),
  disponiveis('Disponíveis'),
  vendidas('Vendidas'),
  paradas('Paradas'),
  reservadas('Reservadas'),
  pendentes('Pendentes');

  const Filtro(this.label);
  final String label;

  bool aceita(Peca p) => switch (this) {
        Filtro.todos => true,
        Filtro.disponiveis => p.estado == Estado.disponivel,
        Filtro.vendidas => p.estado == Estado.vendida,
        Filtro.paradas => p.parada,
        Filtro.reservadas => p.estado == Estado.reservada,
        Filtro.pendentes => p.estado == Estado.pendente,
      };
}

enum Tela {
  geral('Visão geral', Icons.grid_view_rounded),
  estoque('Estoque', Icons.inventory_2_outlined),
  cadastro('Cadastrar peça', Icons.add_rounded),
  consig('Consignantes', Icons.people_outline_rounded),
  fin('Financeiro', Icons.bar_chart_rounded),
  perfil('Meu perfil', Icons.person_outline_rounded),
  ccad('Cadastrar peça', Icons.add_rounded),
  historico('Histórico', Icons.history_rounded);

  const Tela(this.label, this.icone);
  final String label;
  final IconData icone;
}

const navAdmin = [Tela.geral, Tela.estoque, Tela.cadastro, Tela.consig, Tela.fin, Tela.historico];
const navCliente = [Tela.perfil, Tela.ccad];

enum CategoriaHist {
  peca('Peças'),
  consignante('Consignantes'),
  financeiro('Financeiro'),
  acesso('Acesso'),
  sistema('Sistema');

  const CategoriaHist(this.label);
  final String label;
}

class RegistroHistorico {
  const RegistroHistorico({
    required this.id,
    required this.quando,
    required this.email,
    required this.categoria,
    required this.descricao,
  });

  final String id, email, descricao;
  final DateTime? quando;
  final CategoriaHist categoria;

  factory RegistroHistorico.fromMap(String id, Map<String, dynamic> m) => RegistroHistorico(
        id: id,
        quando: m['quando'] is Timestamp ? (m['quando'] as Timestamp).toDate() : null,
        email: m['email'] ?? '',
        categoria: CategoriaHist.values.firstWhere((c) => c.name == m['categoria'], orElse: () => CategoriaHist.sistema),
        descricao: m['descricao'] ?? '',
      );
}

class Solicitacao {
  const Solicitacao({
    required this.uid,
    required this.nome,
    required this.email,
    required this.tel,
    required this.modo,
    required this.verificado,
    required this.versaoPolitica,
    this.aceiteEm,
  });

  final String uid, nome, email, tel, versaoPolitica;
  final Modo modo;
  final bool verificado;
  final DateTime? aceiteEm;

  factory Solicitacao.fromMap(String uid, Map<String, dynamic> m) => Solicitacao(
        uid: uid,
        nome: m['nome'] ?? '',
        email: m['email'] ?? '',
        tel: m['tel'] ?? '',
        modo: Modo.values.firstWhere((x) => x.label == m['modo'], orElse: () => Modo.consignacao),
        verificado: m['verificado'] == true,
        versaoPolitica: m['versaoPolitica'] ?? '',
        aceiteEm: m['aceiteEm'] is Timestamp ? (m['aceiteEm'] as Timestamp).toDate() : null,
      );
}
