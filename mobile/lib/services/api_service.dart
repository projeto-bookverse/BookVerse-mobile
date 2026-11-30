import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/avaliacao.dart';
import '../models/item_estante.dart';
import '../models/livro.dart';
import '../models/usuario.dart';
import '../utils/datas.dart';
import 'api_exception.dart';
import 'dados_simulados.dart';
import 'sessao.dart';

/// Único ponto do app que conversa com a API REST do BookVerse.
///
/// As telas só chamam os métodos desta classe: nenhuma tela monta URL,
/// cabeçalho ou JSON. O app nunca acessa o banco direto: o caminho é sempre
/// app → API REST → PostgreSQL.
///
/// Com [Config.usarDadosSimulados] ligado, os mesmos métodos respondem com
/// dados em memória ([DadosSimulados]) e nenhuma chamada de rede é feita.
class ApiService {
  /// Cliente HTTP usado nas chamadas. Os testes trocam por um cliente falso.
  static http.Client cliente = http.Client();

  /// "API" em memória usada no modo de dados simulados.
  static DadosSimulados simulado = DadosSimulados();

  // ---------------------------------------------------------------------------
  // Login e cadastro
  // ---------------------------------------------------------------------------

  /// `POST /autenticacao/login`: confere e-mail e senha e guarda o token na sessão.
  static Future<void> entrar(String email, String senha) async {
    if (Config.usarDadosSimulados) {
      final usuario = await simulado.entrar(email, senha);
      Sessao.iniciar('token-simulado', usuario);
      return;
    }
    final resposta = await _enviar(
      'POST',
      '/autenticacao/login',
      corpo: {'email': email, 'senha': senha},
    );
    Sessao.iniciar(
      resposta['token'] as String,
      Usuario.fromJson(resposta['usuario'] as Map<String, dynamic>),
    );
  }

  /// `POST /usuarios`: cria a conta. A API sempre cria a conta como LEITOR,
  /// por isso o app nem envia o tipo de conta.
  static Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
    required DateTime dataNascimento,
  }) async {
    if (Config.usarDadosSimulados) {
      await simulado.cadastrar(nome: nome, email: email, senha: senha);
      return;
    }
    await _enviar(
      'POST',
      '/usuarios',
      corpo: {
        'nome': nome,
        'email': email,
        'senha': senha,
        'dataNascimento': Datas.paraApi(dataNascimento),
      },
    );
  }

  /// Sai da conta: esquece o token guardado na memória.
  static void sair() => Sessao.encerrar();

  // ---------------------------------------------------------------------------
  // Catálogo de livros
  // ---------------------------------------------------------------------------

  /// `GET /livros?page=&size=`: uma página do catálogo, em ordem alfabética.
  static Future<PaginaDeLivros> listarLivros({
    int pagina = 0,
    int tamanho = 100,
  }) async {
    if (Config.usarDadosSimulados) {
      return simulado.listarLivros(pagina, tamanho);
    }
    final resposta = await _enviar('GET', '/livros?page=$pagina&size=$tamanho');
    return PaginaDeLivros.fromJson(resposta as Map<String, dynamic>);
  }

  /// Junta todas as páginas do catálogo.
  ///
  /// A API ainda não tem busca por texto, então o app carrega o catálogo e
  /// filtra no próprio aparelho.
  static Future<List<Livro>> listarTodosOsLivros() async {
    final livros = <Livro>[];
    var pagina = 0;
    while (true) {
      final resultado = await listarLivros(pagina: pagina);
      livros.addAll(resultado.livros);
      pagina++;
      if (pagina >= resultado.totalPaginas) break;
    }
    return livros;
  }

  /// `GET /livros/{id}`: detalhes do livro, com a média das notas.
  static Future<Livro> buscarLivro(String livroId) async {
    if (Config.usarDadosSimulados) return simulado.buscarLivro(livroId);
    final resposta = await _enviar('GET', '/livros/$livroId');
    return Livro.fromJson(resposta as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // Avaliações e resenhas
  // ---------------------------------------------------------------------------

  /// `GET /livros/{id}/avaliacoes`: resenhas de todos os leitores, mais recentes primeiro.
  static Future<List<Avaliacao>> listarAvaliacoesDoLivro(String livroId) async {
    if (Config.usarDadosSimulados) {
      return simulado.listarAvaliacoesDoLivro(livroId);
    }
    final resposta = await _enviar('GET', '/livros/$livroId/avaliacoes');
    return _listaDeAvaliacoes(resposta);
  }

  /// `GET /usuarios/{id}/avaliacoes`: avaliações feitas por quem está logado.
  static Future<List<Avaliacao>> listarMinhasAvaliacoes() async {
    final usuarioId = _idDoUsuarioLogado();
    if (Config.usarDadosSimulados) {
      return simulado.listarAvaliacoesDoUsuario(usuarioId);
    }
    final resposta = await _enviar('GET', '/usuarios/$usuarioId/avaliacoes');
    return _listaDeAvaliacoes(resposta);
  }

  /// `POST /avaliacoes`: o autor é o usuário do token, por isso não vai no corpo.
  static Future<Avaliacao> criarAvaliacao({
    required String livroId,
    required int nota,
    String? textoResenha,
    required bool flagSpoiler,
  }) async {
    if (Config.usarDadosSimulados) {
      return simulado.criarAvaliacao(
        usuarioId: _idDoUsuarioLogado(),
        livroId: livroId,
        nota: nota,
        textoResenha: textoResenha,
        flagSpoiler: flagSpoiler,
      );
    }
    final resposta = await _enviar(
      'POST',
      '/avaliacoes',
      corpo: {
        'livroId': livroId,
        'nota': nota,
        'textoResenha': textoResenha,
        'flagSpoiler': flagSpoiler,
      },
    );
    return Avaliacao.fromJson(resposta as Map<String, dynamic>);
  }

  /// `PUT /avaliacoes/{id}`: só o autor consegue alterar (a API responde 403 aos demais).
  static Future<Avaliacao> atualizarAvaliacao(
    String avaliacaoId, {
    required int nota,
    String? textoResenha,
    required bool flagSpoiler,
  }) async {
    if (Config.usarDadosSimulados) {
      return simulado.atualizarAvaliacao(
        avaliacaoId,
        usuarioId: _idDoUsuarioLogado(),
        nota: nota,
        textoResenha: textoResenha,
        flagSpoiler: flagSpoiler,
      );
    }
    final resposta = await _enviar(
      'PUT',
      '/avaliacoes/$avaliacaoId',
      corpo: {
        'nota': nota,
        'textoResenha': textoResenha,
        'flagSpoiler': flagSpoiler,
      },
    );
    return Avaliacao.fromJson(resposta as Map<String, dynamic>);
  }

  /// `DELETE /avaliacoes/{id}`: responde 204, sem corpo.
  static Future<void> excluirAvaliacao(String avaliacaoId) async {
    if (Config.usarDadosSimulados) {
      return simulado.excluirAvaliacao(avaliacaoId, _idDoUsuarioLogado());
    }
    await _enviar('DELETE', '/avaliacoes/$avaliacaoId');
  }

  // ---------------------------------------------------------------------------
  // Estante (o CRUD principal do app)
  // ---------------------------------------------------------------------------

  /// `GET /usuarios/{id}/estante`: todos os livros da estante de quem está logado.
  static Future<List<ItemEstante>> listarMinhaEstante() async {
    final usuarioId = _idDoUsuarioLogado();
    if (Config.usarDadosSimulados) return simulado.listarEstante(usuarioId);
    final resposta = await _enviar('GET', '/usuarios/$usuarioId/estante');
    return (resposta as List<dynamic>)
        .map((item) => ItemEstante.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// `POST /estantes`: adiciona um livro à estante. O dono é o usuário do token.
  static Future<ItemEstante> adicionarNaEstante({
    required String livroId,
    required StatusLeitura status,
    DateTime? dataInicio,
    DateTime? dataFim,
  }) async {
    if (Config.usarDadosSimulados) {
      return simulado.adicionarNaEstante(
        usuarioId: _idDoUsuarioLogado(),
        livroId: livroId,
        status: status,
        dataInicio: dataInicio,
        dataFim: dataFim,
      );
    }
    final resposta = await _enviar(
      'POST',
      '/estantes',
      corpo: {
        'livroId': livroId,
        ..._statusEDatas(status, dataInicio, dataFim),
      },
    );
    return ItemEstante.fromJson(resposta as Map<String, dynamic>);
  }

  /// `PUT /estantes/{id}`: altera o status e as datas de leitura.
  static Future<ItemEstante> atualizarItemDaEstante(
    String itemId, {
    required StatusLeitura status,
    DateTime? dataInicio,
    DateTime? dataFim,
  }) async {
    if (Config.usarDadosSimulados) {
      return simulado.atualizarItemDaEstante(
        itemId,
        usuarioId: _idDoUsuarioLogado(),
        status: status,
        dataInicio: dataInicio,
        dataFim: dataFim,
      );
    }
    final resposta = await _enviar(
      'PUT',
      '/estantes/$itemId',
      corpo: _statusEDatas(status, dataInicio, dataFim),
    );
    return ItemEstante.fromJson(resposta as Map<String, dynamic>);
  }

  /// `DELETE /estantes/{id}`: tira o livro da estante. Responde 204, sem corpo.
  static Future<void> removerItemDaEstante(String itemId) async {
    if (Config.usarDadosSimulados) {
      return simulado.removerItemDaEstante(itemId, _idDoUsuarioLogado());
    }
    await _enviar('DELETE', '/estantes/$itemId');
  }

  // ---------------------------------------------------------------------------
  // Detalhes internos
  // ---------------------------------------------------------------------------

  /// Status em maiúsculas e datas no formato ano-mês-dia (null quando vazias).
  static Map<String, dynamic> _statusEDatas(
    StatusLeitura status,
    DateTime? dataInicio,
    DateTime? dataFim,
  ) {
    return {
      'status': status.valorApi,
      'dataInicio': dataInicio == null ? null : Datas.paraApi(dataInicio),
      'dataFim': dataFim == null ? null : Datas.paraApi(dataFim),
    };
  }

  static List<Avaliacao> _listaDeAvaliacoes(dynamic resposta) {
    return (resposta as List<dynamic>)
        .map((item) => Avaliacao.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static String _idDoUsuarioLogado() {
    final usuario = Sessao.usuario;
    if (usuario == null) {
      throw const ApiException(401, 'Entre na sua conta para continuar.');
    }
    return usuario.id;
  }

  /// Faz a chamada HTTP e devolve o JSON da resposta já convertido.
  ///
  /// Envia o token no cabeçalho `Authorization` quando há alguém logado.
  /// Se a API responder com erro, lança [ApiException] com a mensagem do
  /// campo `detail` (formato Problem Details).
  static Future<dynamic> _enviar(
    String metodo,
    String caminho, {
    Map<String, dynamic>? corpo,
  }) async {
    final url = Uri.parse('${Config.apiUrl}$caminho');
    final cabecalhos = <String, String>{
      'Content-Type': 'application/json',
      if (Sessao.token != null) 'Authorization': 'Bearer ${Sessao.token}',
    };
    final json = corpo == null ? null : jsonEncode(corpo);
    final semConexao =
        'Não foi possível conectar à API em ${Config.apiUrl}. '
        'Verifique se ela está no ar.';

    final http.Response resposta;
    try {
      final chamada = switch (metodo) {
        'GET' => cliente.get(url, headers: cabecalhos),
        'POST' => cliente.post(url, headers: cabecalhos, body: json),
        'PUT' => cliente.put(url, headers: cabecalhos, body: json),
        'DELETE' => cliente.delete(url, headers: cabecalhos),
        _ => throw ArgumentError('Método HTTP não suportado: $metodo'),
      };
      resposta = await chamada.timeout(Config.tempoLimite);
    } on TimeoutException {
      throw const ApiException(
        0,
        'A API demorou demais para responder. Tente novamente.',
      );
    } on SocketException {
      throw ApiException(0, semConexao);
    } on http.ClientException {
      throw ApiException(0, semConexao);
    }

    // A API responde em UTF-8. Decodificar os bytes evita acentos trocados.
    final dados = _lerJson(utf8.decode(resposta.bodyBytes));
    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      return dados;
    }
    throw ApiException(
      resposta.statusCode,
      _mensagemDeErro(resposta.statusCode, dados),
    );
  }

  static dynamic _lerJson(String texto) {
    if (texto.isEmpty) return null;
    try {
      return jsonDecode(texto);
    } on FormatException {
      return null;
    }
  }

  /// Usa a mensagem que a API escreveu no campo `detail`; sem ela, uma mensagem padrão.
  static String _mensagemDeErro(int status, dynamic dados) {
    if (dados is Map && dados['detail'] is String) {
      final detalhe = (dados['detail'] as String).trim();
      if (detalhe.isNotEmpty) return detalhe;
    }
    return switch (status) {
      400 => 'Os dados enviados não são válidos.',
      401 => 'É necessário entrar no sistema para acessar este recurso.',
      403 => 'Você não tem permissão para realizar esta ação.',
      404 => 'Não encontrado.',
      409 => 'Este registro já existe.',
      _ => 'Erro inesperado na API (código $status).',
    };
  }
}
