import '../core/regras.dart';
import 'modelos.dart';

const usuariosIniciais = [
  Usuario(id: 'admin1', email: 'admin1@garimpinhos.com', senha: 'admin123', papel: Papel.admin, nome: 'Admin 1'),
  Usuario(id: 'admin2', email: 'admin2@garimpinhos.com', senha: 'admin456', papel: Papel.admin, nome: 'Admin 2'),
  Usuario(id: 'c1', email: 'ana@email.com', senha: 'cliente123', papel: Papel.cliente),
];

const consignantesIniciais = [
  Consignante(id: 'c1', nome: 'Ana Paula Souza', email: 'ana@email.com', tel: '(11) 98765-4321', modo: Modo.consignacao, credito: 40),
  Consignante(id: 'c2', nome: 'Bruna Lima', email: 'bruna@email.com', tel: '(11) 91234-5678', modo: Modo.consignacao, credito: 0),
  Consignante(id: 'c3', nome: 'Carla Mendes', email: 'carla@email.com', tel: '(11) 99876-1122', modo: Modo.doacao, credito: 85),
  Consignante(id: 'c4', nome: 'Daniela Rocha', email: 'dani@email.com', tel: '(11) 97777-3030', modo: Modo.consignacao, credito: 15),
];

// usados so para popular o firestore pela primeira vez
List<Peca> pecasIniciais() {
  // (nome, tipo, marca, tamanho, categorias, consignante, dias em estoque, valor, estado, vendida há X dias)
  const d = <(String, String, String?, String, List<String>, String, int, double, Estado, int?)>[
    ('Vestido de tule rosa', 'Vestido', 'Tip Top', '4 anos', ['Feminino'], 'c1', 12, 59.9, Estado.disponivel, null),
    ('Jaqueta jeans', 'Jaqueta', 'Hering Kids', '6 anos', ['Unissex'], 'c2', 104, 79.9, Estado.disponivel, null),
    ('Tênis de velcro azul', 'Tênis', 'Klin', '27', ['Calçado', 'Masculino'], 'c3', 40, 49.9, Estado.reservada, null),
    ('Macacão listrado', 'Macacão', null, '9 meses', ['Unissex'], 'c1', 95, 34.9, Estado.disponivel, null),
    ('Body manga longa (kit 3)', 'Body', "Carter's", '6 meses', ['Unissex'], 'c4', 20, 44.9, Estado.vendida, 5),
    ('Tiara de laço', 'Tiara', null, 'Único', ['Acessório'], 'c3', 60, 14.9, Estado.vendida, 12),
    ('Bermuda cargo', 'Bermuda', 'Milon', '8 anos', ['Masculino'], 'c2', 8, 39.9, Estado.vendida, 2),
    ('Saia de pregas', 'Saia', 'Lilica Ripilica', '5 anos', ['Feminino'], 'c4', 130, 42.9, Estado.disponivel, null),
    ('Moletom de dinossauro', 'Moletom', 'Malwee', '3 anos', ['Masculino'], 'c1', 3, 54.9, Estado.pendente, null),
    ('Sandália dourada', 'Sandália', 'Pampili', '24', ['Calçado', 'Feminino'], 'c2', 25, 64.9, Estado.vendida, 20),
    ('Pijama de bichinhos', 'Pijama', 'Hering Kids', '2 anos', ['Unissex'], 'c4', 50, 29.9, Estado.disponivel, null),
  ];
  return [
    for (var i = 0; i < d.length; i++)
      Peca(
        id: '',
        nome: d[i].$1,
        tipo: d[i].$2,
        marca: d[i].$3,
        tam: d[i].$4,
        cat: d[i].$5,
        cons: d[i].$6,
        entrada: ago(d[i].$7),
        valor: d[i].$8,
        estado: d[i].$9,
        venda: d[i].$10 == null ? null : ago(d[i].$10!),
        pub: const ['Loja física', 'Instagram'].sublist(0, 1 + i % 2),
      ),
  ];
}
