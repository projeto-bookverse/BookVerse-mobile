import 'package:bookverse_mobile/models/item_estante.dart';
import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/services/api_exception.dart';
import 'package:bookverse_mobile/services/dados_simulados.dart';
import 'package:flutter_test/flutter_test.dart';

/// O modo simulado precisa se comportar como a API real, para a demonstração
/// funcionar igual com e sem a API no ar.
void main() {
  late DadosSimulados simulado;
  late Usuario leitor;

  setUp(() async {
    simulado = DadosSimulados(atraso: Duration.zero);
    leitor = await simulado.entrar('leitor@bookverse.com', '12345678');
  });

  Future<String> idDoLivro(String titulo) async {
    final pagina = await simulado.listarLivros(0, 100);
    return pagina.livros.firstWhere((livro) => livro.titulo == titulo).id;
  }

  test('deve fazer o ciclo da estante: adicionar, consultar, alterar, consultar de novo e remover', () async {
    final livroId = await idDoLivro('Capitães da Areia');

    final criado = await simulado.adicionarNaEstante(
      usuarioId: leitor.id,
      livroId: livroId,
      status: StatusLeitura.queroLer,
    );
    var estante = await simulado.listarEstante(leitor.id);
    expect(estante.where((i) => i.id == criado.id).single.status, StatusLeitura.queroLer);

    await simulado.atualizarItemDaEstante(
      criado.id,
      usuarioId: leitor.id,
      status: StatusLeitura.lido,
      dataInicio: DateTime(2026, 11, 1),
      dataFim: DateTime(2026, 11, 15),
    );
    estante = await simulado.listarEstante(leitor.id);
    final alterado = estante.where((i) => i.id == criado.id).single;
    expect(alterado.status, StatusLeitura.lido);
    expect(alterado.dataFim, DateTime(2026, 11, 15));

    await simulado.removerItemDaEstante(criado.id, leitor.id);
    estante = await simulado.listarEstante(leitor.id);
    expect(estante.any((i) => i.id == criado.id), isFalse);
  });

  test('deve responder 409 quando o livro já está na estante', () async {
    final livroId = await idDoLivro('Capitães da Areia');
    await simulado.adicionarNaEstante(usuarioId: leitor.id, livroId: livroId, status: StatusLeitura.lendo);

    await expectLater(
      simulado.adicionarNaEstante(usuarioId: leitor.id, livroId: livroId, status: StatusLeitura.lido),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.mensagem, 'mensagem', 'Este livro já está na estante do usuário.'),
      ),
    );
  });

  test('deve responder 400 quando a data de fim é anterior à de início', () async {
    final livroId = await idDoLivro('Capitães da Areia');

    await expectLater(
      simulado.adicionarNaEstante(
        usuarioId: leitor.id,
        livroId: livroId,
        status: StatusLeitura.lido,
        dataInicio: DateTime(2026, 11, 10),
        dataFim: DateTime(2026, 11, 1),
      ),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 400)),
    );
  });

  test('deve responder 401 com a mensagem da API quando a senha está errada', () async {
    await expectLater(
      simulado.entrar('leitor@bookverse.com', 'senha-errada'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.mensagem, 'mensagem', 'E-mail ou senha inválidos.'),
      ),
    );
  });

  test('deve calcular a média das notas do livro como a API (uma casa decimal)', () async {
    final livro = await simulado.buscarLivro(await idDoLivro('Memórias Póstumas de Brás Cubas'));

    expect(livro.totalAvaliacoes, 3);
    expect(livro.mediaNotas, 4.7);
  });

  test('deve impedir uma segunda avaliação do mesmo livro e permitir editar a existente', () async {
    final livroId = await idDoLivro('Capitães da Areia');
    final avaliacao = await simulado.criarAvaliacao(
      usuarioId: leitor.id,
      livroId: livroId,
      nota: 3,
      flagSpoiler: false,
    );

    await expectLater(
      simulado.criarAvaliacao(usuarioId: leitor.id, livroId: livroId, nota: 5, flagSpoiler: false),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 409)),
    );

    final editada = await simulado.atualizarAvaliacao(
      avaliacao.id,
      usuarioId: leitor.id,
      nota: 5,
      flagSpoiler: true,
    );
    expect(editada.nota, 5);
    expect(editada.flagSpoiler, isTrue);
  });
}
