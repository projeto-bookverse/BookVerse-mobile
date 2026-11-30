import 'dart:convert';

import 'package:bookverse_mobile/models/item_estante.dart';
import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/services/api_exception.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers/respostas.dart';

/// Testes do contrato entre o app e a API: rotas, cabeçalhos, formato dos campos
/// e leitura das respostas. A rede é substituída por um cliente falso.
void main() {
  late List<http.Request> requisicoes;

  void responderCom(Future<http.Response> Function(http.Request) resposta) {
    ApiService.cliente = MockClient((requisicao) {
      requisicoes.add(requisicao);
      return resposta(requisicao);
    });
  }

  void entrarComo(String usuarioId) {
    Sessao.iniciar(
      'token-teste',
      Usuario(id: usuarioId, nome: 'Leitora Teste', email: 'leitora@teste.com', tipoConta: 'LEITOR'),
    );
  }

  setUp(() {
    requisicoes = [];
    Sessao.encerrar();
  });

  tearDown(Sessao.encerrar);

  test('entrar deve enviar e-mail e senha e guardar o token e o usuário na sessão', () async {
    responderCom(
      (_) async => respostaJson({
        'token': 'abc.def.ghi',
        'tipo': 'Bearer',
        'expiraEm': '2026-11-19T22:30:00-03:00',
        'usuario': {
          'id': 'u-1',
          'nome': 'Leitora Teste',
          'email': 'leitora@teste.com',
          'tipoConta': 'LEITOR',
        },
      }),
    );

    await ApiService.entrar('leitora@teste.com', 'segredo123');

    final requisicao = requisicoes.single;
    expect(requisicao.method, 'POST');
    expect(requisicao.url.toString(), 'http://10.0.2.2:8080/autenticacao/login');
    expect(jsonDecode(requisicao.body), {'email': 'leitora@teste.com', 'senha': 'segredo123'});
    expect(requisicao.headers.containsKey('Authorization'), isFalse);
    expect(Sessao.token, 'abc.def.ghi');
    expect(Sessao.usuario!.id, 'u-1');
  });

  test('cadastrar deve enviar a data no formato ano-mês-dia e não enviar tipo de conta', () async {
    responderCom((_) async => respostaJson({'id': 'u-2'}, 201));

    await ApiService.cadastrar(
      nome: 'Nova Leitora',
      email: 'nova@teste.com',
      senha: '12345678',
      dataNascimento: DateTime(1995, 4, 12),
    );

    expect(requisicoes.single.url.path, '/usuarios');
    expect(jsonDecode(requisicoes.single.body), {
      'nome': 'Nova Leitora',
      'email': 'nova@teste.com',
      'senha': '12345678',
      'dataNascimento': '1995-04-12',
    });
  });

  test('deve enviar o token no cabeçalho Authorization nas rotas protegidas', () async {
    entrarComo('u-1');
    responderCom((_) async => respostaJson([]));

    await ApiService.listarMinhaEstante();

    expect(requisicoes.single.url.path, '/usuarios/u-1/estante');
    expect(requisicoes.single.headers['Authorization'], 'Bearer token-teste');
  });

  test('adicionarNaEstante deve seguir o contrato: status em maiúsculas, datas ano-mês-dia e sem usuarioId', () async {
    entrarComo('u-1');
    responderCom(
      (_) async => respostaJson({
        'id': 'item-1',
        'usuarioId': 'u-1',
        'livroId': 'l-1',
        'tituloLivro': 'Vidas Secas',
        'status': 'LENDO',
        'dataInicio': '2026-11-01',
        'dataFim': null,
      }, 201),
    );

    final item = await ApiService.adicionarNaEstante(
      livroId: 'l-1',
      status: StatusLeitura.lendo,
      dataInicio: DateTime(2026, 11, 1),
    );

    expect(requisicoes.single.method, 'POST');
    expect(requisicoes.single.url.path, '/estantes');
    expect(jsonDecode(requisicoes.single.body), {
      'livroId': 'l-1',
      'status': 'LENDO',
      'dataInicio': '2026-11-01',
      'dataFim': null,
    });
    expect(item.status, StatusLeitura.lendo);
    expect(item.tituloLivro, 'Vidas Secas');
    expect(item.dataInicio, DateTime(2026, 11, 1));
  });

  test('atualizarItemDaEstante e removerItemDaEstante devem usar PUT e DELETE em /estantes/{id}', () async {
    entrarComo('u-1');
    responderCom((requisicao) async {
      if (requisicao.method == 'DELETE') return respostaSemConteudo();
      return respostaJson({
        'id': 'item-1',
        'usuarioId': 'u-1',
        'livroId': 'l-1',
        'tituloLivro': 'Vidas Secas',
        'status': 'LIDO',
        'dataInicio': null,
        'dataFim': null,
      });
    });

    await ApiService.atualizarItemDaEstante('item-1', status: StatusLeitura.lido);
    await ApiService.removerItemDaEstante('item-1');

    expect(requisicoes.map((r) => '${r.method} ${r.url.path}'), [
      'PUT /estantes/item-1',
      'DELETE /estantes/item-1',
    ]);
    expect(jsonDecode(requisicoes.first.body), {
      'status': 'LIDO',
      'dataInicio': null,
      'dataFim': null,
    });
  });

  test('criarAvaliacao deve enviar a nota como número e o spoiler como verdadeiro/falso', () async {
    entrarComo('u-1');
    responderCom(
      (_) async => respostaJson({
        'id': 'a-1',
        'usuarioId': 'u-1',
        'nomeUsuario': 'Leitora Teste',
        'livroId': 'l-1',
        'nota': 4,
        'textoResenha': null,
        'flagSpoiler': false,
        'criadoEm': '2026-11-19T10:15:30.123456',
      }, 201),
    );

    final avaliacao = await ApiService.criarAvaliacao(livroId: 'l-1', nota: 4, flagSpoiler: false);

    expect(jsonDecode(requisicoes.single.body), {
      'livroId': 'l-1',
      'nota': 4,
      'textoResenha': null,
      'flagSpoiler': false,
    });
    expect(avaliacao.nota, 4);
    expect(avaliacao.criadoEm, isNotNull);
  });

  test('deve lançar ApiException com a mensagem do campo detail quando a API recusa', () async {
    entrarComo('u-1');
    responderCom((_) async => respostaErro(409, 'Este livro já está na estante do usuário.'));

    await expectLater(
      ApiService.adicionarNaEstante(livroId: 'l-1', status: StatusLeitura.queroLer),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 409)
            .having((e) => e.mensagem, 'mensagem', 'Este livro já está na estante do usuário.'),
      ),
    );
  });

  test('deve usar uma mensagem padrão quando o erro não traz detail', () async {
    entrarComo('u-1');
    responderCom((_) async => http.Response('<html>erro</html>', 500));

    await expectLater(
      ApiService.listarMinhaEstante(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensagem,
          'mensagem',
          'Erro inesperado na API (código 500).',
        ),
      ),
    );
  });

  test('deve avisar que não conseguiu conectar quando a API está fora do ar', () async {
    entrarComo('u-1');
    responderCom((_) async => throw http.ClientException('Connection refused'));

    await expectLater(
      ApiService.listarMinhaEstante(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 0)
            .having((e) => e.mensagem, 'mensagem', contains('Verifique se ela está no ar')),
      ),
    );
  });

  test('deve ler acentos corretamente mesmo sem charset no cabeçalho', () async {
    entrarComo('u-1');
    responderCom(
      (_) async => respostaJson(
        livroJson(id: 'l-1', titulo: 'Memórias Póstumas de Brás Cubas', autor: 'Machado de Assis'),
      ),
    );

    final livro = await ApiService.buscarLivro('l-1');

    expect(livro.titulo, 'Memórias Póstumas de Brás Cubas');
  });

  test('listarTodosOsLivros deve juntar todas as páginas do catálogo', () async {
    entrarComo('u-1');
    responderCom((requisicao) async {
      final pagina = int.parse(requisicao.url.queryParameters['page']!);
      return respostaJson(
        paginaJson(
          [livroJson(id: 'l-$pagina', titulo: 'Livro $pagina')],
          pagina: pagina,
          totalPaginas: 2,
        ),
      );
    });

    final livros = await ApiService.listarTodosOsLivros();

    expect(livros.map((l) => l.titulo), ['Livro 0', 'Livro 1']);
    expect(requisicoes.map((r) => r.url.query), ['page=0&size=100', 'page=1&size=100']);
  });
}
