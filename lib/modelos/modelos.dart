import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/regras.dart';

enum Papel { admin, cliente }

class Usuario {
  const Usuario({required this.id, required this.email, required this.senha, required this.papel, this.nome});
  final String id, email, senha;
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
  });

  final int id;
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

  bool get emEstoque => estado != Estado.vendida && estado != Estado.pendente;
  bool get parada => emEstoque && dias(entrada) > kPrazoMax;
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
  ccad('Cadastrar peça', Icons.add_rounded);

  const Tela(this.label, this.icone);
  final String label;
  final IconData icone;
}

const navAdmin = [Tela.geral, Tela.estoque, Tela.cadastro, Tela.consig, Tela.fin];
const navCliente = [Tela.perfil, Tela.ccad];
