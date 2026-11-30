import 'dart:convert';

import 'package:http/http.dart' as http;

/// Resposta de sucesso em JSON, codificada em UTF-8 como a API real faz
/// (sem `charset` no cabeçalho, igual ao Spring).
http.Response respostaJson(Object? dados, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(dados)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

/// Resposta de erro no formato Problem Details, igual à da API real.
http.Response respostaErro(int status, String detalhe) {
  return http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'type': 'about:blank',
        'title': 'Erro',
        'status': status,
        'detail': detalhe,
        'instance': '/rota',
      }),
    ),
    status,
    headers: {'content-type': 'application/problem+json'},
  );
}

/// Resposta 204 No Content, usada pelos DELETE.
http.Response respostaSemConteudo() => http.Response('', 204);

/// JSON de um livro no formato de `LivroResponse`.
Map<String, dynamic> livroJson({
  required String id,
  required String titulo,
  String autor = 'Autor Teste',
  String genero = 'Romance',
  double mediaNotas = 0.0,
  int totalAvaliacoes = 0,
}) {
  return {
    'id': id,
    'titulo': titulo,
    'autor': autor,
    'isbn': null,
    'capaUrl': null,
    'sinopse': 'Sinopse de $titulo.',
    'genero': genero,
    'anoPublicacao': 2000,
    'numPaginas': 100,
    'mediaNotas': mediaNotas,
    'totalAvaliacoes': totalAvaliacoes,
  };
}

/// JSON de uma página do catálogo no formato de `PaginaResponse`.
Map<String, dynamic> paginaJson(
  List<Map<String, dynamic>> livros, {
  int pagina = 0,
  int totalPaginas = 1,
}) {
  return {
    'conteudo': livros,
    'pagina': pagina,
    'tamanho': 100,
    'totalItens': livros.length,
    'totalPaginas': totalPaginas,
  };
}
