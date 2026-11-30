import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'respostas.dart';

/// API falsa para os testes de fluxo: responde às rotas de livro e de estante
/// seguindo o contrato da API real (token obrigatório, 201/200/204, 409 para
/// livro repetido, 400 para datas invertidas) e guarda os dados em memória.
class ApiFalsa {
  final String token;
  final String usuarioId;
  final List<Map<String, dynamic>> livros;
  final List<Map<String, dynamic>> estante = [];

  /// Cada chamada recebida, no formato "MÉTODO /caminho".
  final List<String> chamadas = [];
  int _proximoId = 1;

  ApiFalsa({required this.token, required this.usuarioId, required this.livros});

  http.Client get cliente => MockClient(_responder);

  int quantasVezes(String chamada) => chamadas.where((c) => c == chamada).length;

  Future<http.Response> _responder(http.Request requisicao) async {
    final metodo = requisicao.method;
    final caminho = requisicao.url.path;
    chamadas.add('$metodo $caminho');

    if (requisicao.headers['Authorization'] != 'Bearer $token') {
      return respostaErro(401, 'É necessário entrar no sistema para acessar este recurso.');
    }

    if (metodo == 'GET' && caminho == '/livros') return respostaJson(paginaJson(livros));

    final livroAvaliacoes = RegExp(r'^/livros/([^/]+)/avaliacoes$').firstMatch(caminho);
    if (metodo == 'GET' && livroAvaliacoes != null) return respostaJson([]);

    final livro = RegExp(r'^/livros/([^/]+)$').firstMatch(caminho);
    if (metodo == 'GET' && livro != null) {
      final encontrado = _livro(livro.group(1)!);
      return encontrado == null
          ? respostaErro(404, 'Livro não encontrado.')
          : respostaJson(encontrado);
    }

    if (metodo == 'GET' && caminho == '/usuarios/$usuarioId/estante') {
      return respostaJson(estante);
    }

    if (metodo == 'POST' && caminho == '/estantes') {
      final corpo = jsonDecode(requisicao.body) as Map<String, dynamic>;
      final livroId = corpo['livroId'] as String;
      final livroDoItem = _livro(livroId);
      if (livroDoItem == null) return respostaErro(404, 'Livro não encontrado.');
      if (estante.any((item) => item['livroId'] == livroId)) {
        return respostaErro(409, 'Este livro já está na estante do usuário.');
      }
      final erroDatas = _conferirDatas(corpo);
      if (erroDatas != null) return erroDatas;
      final item = {
        'id': 'item-${_proximoId++}',
        'usuarioId': usuarioId,
        'livroId': livroId,
        'tituloLivro': livroDoItem['titulo'],
        'status': corpo['status'],
        'dataInicio': corpo['dataInicio'],
        'dataFim': corpo['dataFim'],
      };
      estante.add(item);
      return respostaJson(item, 201);
    }

    final itemEstante = RegExp(r'^/estantes/([^/]+)$').firstMatch(caminho);
    if (itemEstante != null) {
      final id = itemEstante.group(1)!;
      final posicao = estante.indexWhere((item) => item['id'] == id);
      if (posicao < 0) return respostaErro(404, 'Item da estante não encontrado.');
      if (metodo == 'PUT') {
        final corpo = jsonDecode(requisicao.body) as Map<String, dynamic>;
        final erroDatas = _conferirDatas(corpo);
        if (erroDatas != null) return erroDatas;
        estante[posicao] = {
          ...estante[posicao],
          'status': corpo['status'],
          'dataInicio': corpo['dataInicio'],
          'dataFim': corpo['dataFim'],
        };
        return respostaJson(estante[posicao]);
      }
      if (metodo == 'DELETE') {
        estante.removeAt(posicao);
        return respostaSemConteudo();
      }
    }

    return respostaErro(404, 'Rota não existe na API falsa: $metodo $caminho');
  }

  Map<String, dynamic>? _livro(String id) {
    for (final livro in livros) {
      if (livro['id'] == id) return livro;
    }
    return null;
  }

  http.Response? _conferirDatas(Map<String, dynamic> corpo) {
    final inicio = corpo['dataInicio'] as String?;
    final fim = corpo['dataFim'] as String?;
    if (inicio != null && fim != null && fim.compareTo(inicio) < 0) {
      return respostaErro(400, 'A data de fim não pode ser anterior à data de início.');
    }
    return null;
  }
}
