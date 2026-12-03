import 'package:flutter_test/flutter_test.dart';
import 'package:smartbrecho_garimpinhos/core/regras.dart';
import 'package:smartbrecho_garimpinhos/modelos/modelos.dart';

Peca peca({int diasEmEstoque = 0, Estado estado = Estado.disponivel, double valor = 100}) => Peca(
      id: 'p',
      nome: 'Peça de teste',
      tipo: 'Vestido',
      tam: '4 anos',
      cat: const ['Feminino'],
      cons: 'c1',
      entrada: ago(diasEmEstoque),
      valor: valor,
      estado: estado,
    );

void main() {
  group('Regras da loja', () {
    test('prazo máximo é de 90 dias e a comissão é de 50%', () {
      expect(kPrazoMax, 90);
      expect(kComissao, 0.5);
    });

    test('peça disponível com mais de 90 dias está parada', () {
      expect(peca(diasEmEstoque: 91).parada, isTrue);
    });

    test('peça com exatamente 90 dias ainda não está parada', () {
      expect(peca(diasEmEstoque: 90).parada, isFalse);
    });

    test('peça vendida ou pendente nunca conta como parada', () {
      expect(peca(diasEmEstoque: 200, estado: Estado.vendida).parada, isFalse);
      expect(peca(diasEmEstoque: 200, estado: Estado.pendente).parada, isFalse);
    });

    test('peça reservada com mais de 90 dias está parada', () {
      expect(peca(diasEmEstoque: 120, estado: Estado.reservada).parada, isTrue);
    });

    test('repasse é 50% da soma das vendas', () {
      final vendidas = [peca(valor: 100, estado: Estado.vendida), peca(valor: 50, estado: Estado.vendida)];
      expect(soma(vendidas), 150);
      expect(somaComissao(vendidas), 75);
    });
  });

  group('Filtros do estoque', () {
    final disponivel = peca();
    final vendida = peca(estado: Estado.vendida);
    final pendente = peca(estado: Estado.pendente);
    final parada = peca(diasEmEstoque: 100);

    test('cada filtro aceita só o estado correspondente', () {
      expect(Filtro.disponiveis.aceita(disponivel), isTrue);
      expect(Filtro.disponiveis.aceita(vendida), isFalse);
      expect(Filtro.vendidas.aceita(vendida), isTrue);
      expect(Filtro.pendentes.aceita(pendente), isTrue);
      expect(Filtro.pendentes.aceita(disponivel), isFalse);
    });

    test('filtro de paradas usa o prazo de 90 dias', () {
      expect(Filtro.paradas.aceita(parada), isTrue);
      expect(Filtro.paradas.aceita(disponivel), isFalse);
    });

    test('filtro "todos" aceita qualquer peça', () {
      for (final p in [disponivel, vendida, pendente, parada]) {
        expect(Filtro.todos.aceita(p), isTrue);
      }
    });
  });

  group('Validações de formulário', () {
    test('lê valores no formato brasileiro e no formato com ponto', () {
      expect(lerValor('59,90'), 59.9);
      expect(lerValor('1.234,50'), 1234.5);
      expect(lerValor('59.90'), 59.9);
      expect(lerValor('abc'), isNull);
    });

    test('campo obrigatório recusa texto vazio ou só com espaços', () {
      expect(obrigatorio(''), isNotNull);
      expect(obrigatorio('   '), isNotNull);
      expect(obrigatorio(null), isNotNull);
      expect(obrigatorio('Vestido'), isNull);
    });

    test('telefone precisa ter DDD', () {
      expect(validarTelefone('(11) 91234-5678'), isNull);
      expect(validarTelefone('11912345678'), isNull);
      expect(validarTelefone('91234-5678'), isNotNull);
      expect(validarTelefone(''), isNotNull);
    });
  });

  group('Formatação', () {
    test('dias no singular e no plural', () {
      expect(diasTxt(1), '1 dia');
      expect(diasTxt(2), '2 dias');
    });

    test('contagem de dias desde a entrada', () {
      expect(dias(ago(10)), 10);
    });

    test('valores em reais', () {
      expect(brl(59.9), contains('59,90'));
      expect(brl(59.9), contains(r'R$'));
    });
  });
}
