import 'package:bookverse_mobile/models/item_estante.dart';
import 'package:bookverse_mobile/utils/datas.dart';
import 'package:bookverse_mobile/utils/texto.dart';
import 'package:bookverse_mobile/utils/validadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validadores.nota', () {
    test('deve aceitar as notas de 1 a 5', () {
      for (var nota = 1; nota <= 5; nota++) {
        expect(Validadores.nota(nota), isNull, reason: 'nota $nota');
      }
    });

    test('deve recusar nota vazia, 0, 6 e negativa', () {
      for (final nota in [null, 0, 6, -1]) {
        expect(Validadores.nota(nota), 'Escolha uma nota de 1 a 5.', reason: 'nota $nota');
      }
    });
  });

  group('Validadores.email', () {
    test('deve pedir o e-mail quando está vazio ou só com espaços', () {
      expect(Validadores.email(''), 'Informe seu e-mail.');
      expect(Validadores.email('   '), 'Informe seu e-mail.');
    });

    test('deve recusar e-mail sem @ ou sem domínio', () {
      expect(Validadores.email('leitor'), 'Digite um e-mail válido.');
      expect(Validadores.email('leitor@bookverse'), 'Digite um e-mail válido.');
    });

    test('deve aceitar e-mail válido mesmo com espaços nas pontas', () {
      expect(Validadores.email(' leitor@bookverse.com '), isNull);
    });
  });

  group('Validadores de senha', () {
    test('deve exigir pelo menos 8 caracteres no cadastro, como a API', () {
      expect(Validadores.senhaCadastro('1234567'), 'A senha deve ter pelo menos 8 caracteres.');
      expect(Validadores.senhaCadastro('12345678'), isNull);
    });

    test('deve recusar confirmação diferente da senha', () {
      expect(Validadores.confirmacaoSenha('abcdefgh', 'abcdefgi'), 'As senhas não são iguais.');
      expect(Validadores.confirmacaoSenha('abcdefgh', 'abcdefgh'), isNull);
    });
  });

  group('Validadores.dataNascimento', () {
    test('deve recusar data vazia e data no futuro', () {
      expect(Validadores.dataNascimento(null), 'Informe a data de nascimento.');
      final amanha = Datas.hoje().add(const Duration(days: 1));
      expect(
        Validadores.dataNascimento(amanha),
        'A data de nascimento não pode estar no futuro.',
      );
    });

    test('deve aceitar uma data no passado', () {
      expect(Validadores.dataNascimento(DateTime(2000, 4, 12)), isNull);
    });
  });

  group('Validadores.datasLeitura', () {
    test('deve recusar data de fim anterior à de início', () {
      expect(
        Validadores.datasLeitura(DateTime(2026, 11, 10), DateTime(2026, 11, 1)),
        'A data de fim não pode ser anterior à data de início.',
      );
    });

    test('deve aceitar datas iguais, em ordem ou ausentes', () {
      expect(Validadores.datasLeitura(DateTime(2026, 11, 1), DateTime(2026, 11, 1)), isNull);
      expect(Validadores.datasLeitura(DateTime(2026, 11, 1), DateTime(2026, 11, 10)), isNull);
      expect(Validadores.datasLeitura(null, DateTime(2026, 11, 10)), isNull);
      expect(Validadores.datasLeitura(DateTime(2026, 11, 1), null), isNull);
    });
  });

  test('Validadores.statusLeitura deve exigir um status', () {
    expect(Validadores.statusLeitura(null), 'Escolha o status de leitura.');
    expect(Validadores.statusLeitura(StatusLeitura.lendo), isNull);
  });

  group('Datas', () {
    test('deve converter para o formato ano-mês-dia da API, com zeros à esquerda', () {
      expect(Datas.paraApi(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('deve ler a data da API e mostrar no formato dia/mês/ano', () {
      final data = Datas.daApi('2026-11-19');
      expect(data, DateTime(2026, 11, 19));
      expect(Datas.paraTela(data), '19/11/2026');
    });

    test('deve tratar data vazia da API como ausente', () {
      expect(Datas.daApi(null), isNull);
      expect(Datas.paraTela(null), '—');
    });
  });

  group('Texto', () {
    test('deve ignorar acentos e maiúsculas na busca', () {
      expect(Texto.normalizar('Grande Sertão: Veredas'), 'grande sertao: veredas');
      expect(Texto.normalizar('FICÇÃO'), 'ficcao');
    });

    test('deve formatar a nota com uma casa decimal e vírgula', () {
      expect(Texto.nota(4.25), '4,3');
      expect(Texto.nota(5), '5,0');
    });
  });

  test('StatusLeitura deve usar os valores em maiúsculas do contrato da API', () {
    expect(StatusLeitura.values.map((s) => s.valorApi), [
      'QUERO_LER',
      'LENDO',
      'LIDO',
      'ABANDONADO',
    ]);
    expect(StatusLeitura.daApi('QUERO_LER'), StatusLeitura.queroLer);
  });
}
