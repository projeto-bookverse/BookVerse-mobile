import 'dart:math';

import '../models/avaliacao.dart';
import '../models/item_estante.dart';
import '../models/livro.dart';
import '../models/usuario.dart';
import 'api_exception.dart';

/// "API" em memória, usada quando `Config.usarDadosSimulados` é `true`.
///
/// Segue as mesmas regras e as mesmas mensagens da API real (409 para item
/// repetido, 400 para datas invertidas, 404 para o que não existe), para o app
/// se comportar igual nos dois modos. Tudo some quando o app é fechado.
///
/// Conta de demonstração: `leitor@bookverse.com`, senha `12345678`.
class DadosSimulados {
  /// Espera artificial em cada chamada, para a tela de "carregando" aparecer
  /// como apareceria com a API real. Os testes usam zero.
  final Duration atraso;

  final Random _aleatorio = Random();
  final List<_ContaSimulada> _contas = [];
  final List<Livro> _livros = [];
  final List<Avaliacao> _avaliacoes = [];
  final List<ItemEstante> _estante = [];

  DadosSimulados({this.atraso = const Duration(milliseconds: 400)}) {
    _preencher();
  }

  // ---------------------------------------------------------------------------
  // Login e cadastro
  // ---------------------------------------------------------------------------

  Future<Usuario> entrar(String email, String senha) async {
    await Future.delayed(atraso);
    final emailNormalizado = email.trim().toLowerCase();
    for (final conta in _contas) {
      if (conta.usuario.email == emailNormalizado && conta.senha == senha) {
        return conta.usuario;
      }
    }
    throw const ApiException(401, 'E-mail ou senha inválidos.');
  }

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    await Future.delayed(atraso);
    final emailNormalizado = email.trim().toLowerCase();
    if (_contas.any((conta) => conta.usuario.email == emailNormalizado)) {
      throw ApiException(
        409,
        'Já existe um usuário cadastrado com o e-mail: $emailNormalizado',
      );
    }
    _contas.add(
      _ContaSimulada(
        Usuario(
          id: _novoId(),
          nome: nome.trim(),
          email: emailNormalizado,
          tipoConta: 'LEITOR',
        ),
        senha,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Catálogo
  // ---------------------------------------------------------------------------

  Future<PaginaDeLivros> listarLivros(int pagina, int tamanho) async {
    await Future.delayed(atraso);
    final ordenados = _livros.map(_comMedia).toList()
      ..sort((a, b) => a.titulo.compareTo(b.titulo));
    final inicio = min(pagina * tamanho, ordenados.length);
    final fim = min(inicio + tamanho, ordenados.length);
    return PaginaDeLivros(
      livros: ordenados.sublist(inicio, fim),
      pagina: pagina,
      totalPaginas: (ordenados.length / tamanho).ceil(),
      totalItens: ordenados.length,
    );
  }

  Future<Livro> buscarLivro(String livroId) async {
    await Future.delayed(atraso);
    return _comMedia(_livro(livroId));
  }

  // ---------------------------------------------------------------------------
  // Avaliações
  // ---------------------------------------------------------------------------

  Future<List<Avaliacao>> listarAvaliacoesDoLivro(String livroId) async {
    await Future.delayed(atraso);
    _livro(livroId);
    return _maisRecentesPrimeiro(
      _avaliacoes.where((avaliacao) => avaliacao.livroId == livroId),
    );
  }

  Future<List<Avaliacao>> listarAvaliacoesDoUsuario(String usuarioId) async {
    await Future.delayed(atraso);
    return _maisRecentesPrimeiro(
      _avaliacoes.where((avaliacao) => avaliacao.usuarioId == usuarioId),
    );
  }

  Future<Avaliacao> criarAvaliacao({
    required String usuarioId,
    required String livroId,
    required int nota,
    String? textoResenha,
    required bool flagSpoiler,
  }) async {
    await Future.delayed(atraso);
    _livro(livroId);
    _conferirNota(nota);
    if (_avaliacoes.any((a) => a.usuarioId == usuarioId && a.livroId == livroId)) {
      throw const ApiException(409, 'Este usuário já avaliou este livro.');
    }
    final avaliacao = Avaliacao(
      id: _novoId(),
      usuarioId: usuarioId,
      nomeUsuario: _usuario(usuarioId).nome,
      livroId: livroId,
      nota: nota,
      textoResenha: textoResenha,
      flagSpoiler: flagSpoiler,
      criadoEm: DateTime.now(),
    );
    _avaliacoes.add(avaliacao);
    return avaliacao;
  }

  Future<Avaliacao> atualizarAvaliacao(
    String avaliacaoId, {
    required String usuarioId,
    required int nota,
    String? textoResenha,
    required bool flagSpoiler,
  }) async {
    await Future.delayed(atraso);
    _conferirNota(nota);
    final posicao = _posicaoDaAvaliacao(avaliacaoId, usuarioId);
    final antiga = _avaliacoes[posicao];
    final nova = Avaliacao(
      id: antiga.id,
      usuarioId: antiga.usuarioId,
      nomeUsuario: antiga.nomeUsuario,
      livroId: antiga.livroId,
      nota: nota,
      textoResenha: textoResenha,
      flagSpoiler: flagSpoiler,
      criadoEm: antiga.criadoEm,
    );
    _avaliacoes[posicao] = nova;
    return nova;
  }

  Future<void> excluirAvaliacao(String avaliacaoId, String usuarioId) async {
    await Future.delayed(atraso);
    _avaliacoes.removeAt(_posicaoDaAvaliacao(avaliacaoId, usuarioId));
  }

  // ---------------------------------------------------------------------------
  // Estante
  // ---------------------------------------------------------------------------

  Future<List<ItemEstante>> listarEstante(String usuarioId) async {
    await Future.delayed(atraso);
    return _estante.where((item) => item.usuarioId == usuarioId).toList();
  }

  Future<ItemEstante> adicionarNaEstante({
    required String usuarioId,
    required String livroId,
    required StatusLeitura status,
    DateTime? dataInicio,
    DateTime? dataFim,
  }) async {
    await Future.delayed(atraso);
    _conferirDatas(dataInicio, dataFim);
    final livro = _livro(livroId);
    if (_estante.any((i) => i.usuarioId == usuarioId && i.livroId == livroId)) {
      throw const ApiException(409, 'Este livro já está na estante do usuário.');
    }
    final item = ItemEstante(
      id: _novoId(),
      usuarioId: usuarioId,
      livroId: livroId,
      tituloLivro: livro.titulo,
      status: status,
      dataInicio: dataInicio,
      dataFim: dataFim,
    );
    _estante.add(item);
    return item;
  }

  Future<ItemEstante> atualizarItemDaEstante(
    String itemId, {
    required String usuarioId,
    required StatusLeitura status,
    DateTime? dataInicio,
    DateTime? dataFim,
  }) async {
    await Future.delayed(atraso);
    _conferirDatas(dataInicio, dataFim);
    final posicao = _posicaoDoItem(itemId, usuarioId);
    final antigo = _estante[posicao];
    final novo = ItemEstante(
      id: antigo.id,
      usuarioId: antigo.usuarioId,
      livroId: antigo.livroId,
      tituloLivro: antigo.tituloLivro,
      status: status,
      dataInicio: dataInicio,
      dataFim: dataFim,
    );
    _estante[posicao] = novo;
    return novo;
  }

  Future<void> removerItemDaEstante(String itemId, String usuarioId) async {
    await Future.delayed(atraso);
    _estante.removeAt(_posicaoDoItem(itemId, usuarioId));
  }

  // ---------------------------------------------------------------------------
  // Regras e buscas internas (as mesmas checagens da API real)
  // ---------------------------------------------------------------------------

  Livro _livro(String livroId) {
    for (final livro in _livros) {
      if (livro.id == livroId) return livro;
    }
    throw const ApiException(404, 'Livro não encontrado.');
  }

  Usuario _usuario(String usuarioId) {
    for (final conta in _contas) {
      if (conta.usuario.id == usuarioId) return conta.usuario;
    }
    throw const ApiException(404, 'Usuário não encontrado.');
  }

  int _posicaoDaAvaliacao(String avaliacaoId, String usuarioId) {
    final posicao = _avaliacoes.indexWhere((a) => a.id == avaliacaoId);
    if (posicao < 0) throw const ApiException(404, 'Avaliação não encontrada.');
    if (_avaliacoes[posicao].usuarioId != usuarioId) {
      throw const ApiException(
        403,
        'Somente o autor da avaliação pode alterá-la ou excluí-la.',
      );
    }
    return posicao;
  }

  int _posicaoDoItem(String itemId, String usuarioId) {
    final posicao = _estante.indexWhere((item) => item.id == itemId);
    if (posicao < 0) {
      throw const ApiException(404, 'Item da estante não encontrado.');
    }
    if (_estante[posicao].usuarioId != usuarioId) {
      throw const ApiException(
        403,
        'Somente o dono do item pode alterá-lo ou removê-lo.',
      );
    }
    return posicao;
  }

  void _conferirNota(int nota) {
    if (nota < 1 || nota > 5) {
      throw const ApiException(400, 'A nota deve ser entre 1 e 5.');
    }
  }

  void _conferirDatas(DateTime? inicio, DateTime? fim) {
    if (inicio != null && fim != null && fim.isBefore(inicio)) {
      throw const ApiException(
        400,
        'A data de fim não pode ser anterior à data de início.',
      );
    }
  }

  /// Livro com a média e o total de avaliações calculados na hora, como a API faz.
  Livro _comMedia(Livro livro) {
    final notas = _avaliacoes
        .where((avaliacao) => avaliacao.livroId == livro.id)
        .map((avaliacao) => avaliacao.nota)
        .toList();
    if (notas.isEmpty) return livro.comMedia(0.0, 0);
    final media = notas.reduce((a, b) => a + b) / notas.length;
    return livro.comMedia((media * 10).round() / 10, notas.length);
  }

  List<Avaliacao> _maisRecentesPrimeiro(Iterable<Avaliacao> avaliacoes) {
    final lista = avaliacoes.toList();
    lista.sort((a, b) {
      final dataA = a.criadoEm ?? DateTime(2000);
      final dataB = b.criadoEm ?? DateTime(2000);
      return dataB.compareTo(dataA);
    });
    return lista;
  }

  /// Gera um identificador no formato UUID, como os IDs da API.
  String _novoId() {
    String hex(int tamanho) => List.generate(
      tamanho,
      (_) => _aleatorio.nextInt(16).toRadixString(16),
    ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
  }

  // ---------------------------------------------------------------------------
  // Dados iniciais (livros copiados do seed do catálogo da API)
  // ---------------------------------------------------------------------------

  void _preencher() {
    final leitor = Usuario(
      id: _novoId(),
      nome: 'Leitor Demo',
      email: 'leitor@bookverse.com',
      tipoConta: 'LEITOR',
    );
    final marina = Usuario(
      id: _novoId(),
      nome: 'Marina Costa',
      email: 'marina@bookverse.com',
      tipoConta: 'LEITOR',
    );
    final rafael = Usuario(
      id: _novoId(),
      nome: 'Rafael Mendes',
      email: 'rafael@bookverse.com',
      tipoConta: 'LEITOR',
    );
    _contas.addAll([
      _ContaSimulada(leitor, '12345678'),
      _ContaSimulada(marina, '12345678'),
      _ContaSimulada(rafael, '12345678'),
    ]);

    Livro livro(
      String titulo,
      String autor,
      String genero,
      String isbn,
      String sinopse,
      int ano,
      int paginas,
    ) {
      return Livro(
        id: _novoId(),
        titulo: titulo,
        autor: autor,
        genero: genero,
        isbn: isbn,
        capaUrl: 'https://covers.openlibrary.org/b/isbn/$isbn-L.jpg',
        sinopse: sinopse,
        anoPublicacao: ano,
        numPaginas: paginas,
      );
    }

    // Só livros do seed que têm capa real no Open Library.
    final memoriasPostumas = livro(
      'Memórias Póstumas de Brás Cubas',
      'Machado de Assis',
      'Romance',
      '9788506004234',
      'Um defunto autor narra, com ironia, a própria vida e as vaidades da '
          'sociedade carioca do século XIX.',
      1881,
      242,
    );
    final capitaesDaAreia = livro(
      'Capitães da Areia',
      'Jorge Amado',
      'Romance',
      '9788510053068',
      'Um grupo de meninos abandonados sobrevive nas ruas de Salvador entre '
          'aventuras e pequenos crimes.',
      1937,
      283,
    );
    final quartoDeDespejo = livro(
      'Quarto de Despejo',
      'Carolina Maria de Jesus',
      'Biografia',
      '9788508105311',
      'O diário de uma catadora de papel que retrata o dia a dia da favela do '
          'Canindé, em São Paulo.',
      1960,
      182,
    );
    final mil984 = livro(
      '1984',
      'George Orwell',
      'Ficção Científica',
      '9788582851197',
      'Winston Smith vive sob a vigilância constante do Grande Irmão em um '
          'Estado totalitário.',
      1949,
      318,
    );
    final hobbit = livro(
      'O Hobbit',
      'J.R.R. Tolkien',
      'Fantasia',
      '9788595086081',
      'Bilbo Bolseiro é arrastado para uma jornada para recuperar o tesouro '
          'guardado pelo dragão Smaug.',
      1937,
      310,
    );
    final pequenoPrincipe = livro(
      'O Pequeno Príncipe',
      'Antoine de Saint-Exupéry',
      'Infantil',
      '9788522031450',
      'Um aviador perdido no deserto conhece um pequeno príncipe vindo de outro planeta.',
      1943,
      96,
    );
    final codigoDaVinci = livro(
      'O Código Da Vinci',
      'Dan Brown',
      'Suspense',
      '9788580416251',
      'Robert Langdon investiga um assassinato no Louvre e descobre um segredo '
          'guardado por séculos.',
      2003,
      489,
    );
    final harryPotter = livro(
      'Harry Potter e a Pedra Filosofal',
      'J.K. Rowling',
      'Fantasia',
      '9788532530271',
      'Harry descobre que é bruxo e começa seus estudos na Escola de Magia e '
          'Bruxaria de Hogwarts.',
      1997,
      302,
    );
    final tortoArado = livro(
      'Torto Arado',
      'Itamar Vieira Junior',
      'Romance',
      '9781839766428',
      'As irmãs Bibiana e Belonísia crescem em uma fazenda do sertão baiano '
          'marcada pela herança da escravidão.',
      2019,
      280,
    );
    _livros.addAll([
      memoriasPostumas,
      capitaesDaAreia,
      quartoDeDespejo,
      mil984,
      hobbit,
      pequenoPrincipe,
      codigoDaVinci,
      harryPotter,
      tortoArado,
    ]);

    Avaliacao avaliacao(
      Usuario autor,
      Livro livro,
      int nota,
      String texto,
      DateTime data, {
      bool spoiler = false,
    }) {
      return Avaliacao(
        id: _novoId(),
        usuarioId: autor.id,
        nomeUsuario: autor.nome,
        livroId: livro.id,
        nota: nota,
        textoResenha: texto,
        flagSpoiler: spoiler,
        criadoEm: data,
      );
    }

    _avaliacoes.addAll([
      avaliacao(
        marina,
        memoriasPostumas,
        5,
        'O defunto autor mais irônico da literatura. Releio e rio sempre.',
        DateTime(2026, 10, 28),
      ),
      avaliacao(
        rafael,
        memoriasPostumas,
        4,
        'Um narrador nada confiável, o que deixa tudo mais interessante.',
        DateTime(2026, 10, 25),
      ),
      avaliacao(
        marina,
        tortoArado,
        5,
        'Bibiana e Belonísia continuam conversando com a gente muito depois do fim.',
        DateTime(2026, 10, 30),
      ),
      avaliacao(
        rafael,
        harryPotter,
        4,
        'Uma aventura que nunca envelhece. Impossível não querer conhecer Hogwarts.',
        DateTime(2026, 10, 12),
      ),
      avaliacao(
        marina,
        mil984,
        5,
        'O final, com Winston aprendendo a amar o Grande Irmão, é devastador.',
        DateTime(2026, 10, 22),
        spoiler: true,
      ),
      avaliacao(
        rafael,
        hobbit,
        5,
        'Aventura leve e divertida, ótima porta de entrada para a Terra-média.',
        DateTime(2026, 10, 19),
      ),
      avaliacao(
        leitor,
        memoriasPostumas,
        5,
        'Clássico que merece cada estrela.',
        DateTime(2026, 9, 21),
      ),
    ]);

    _estante.addAll([
      ItemEstante(
        id: _novoId(),
        usuarioId: leitor.id,
        livroId: memoriasPostumas.id,
        tituloLivro: memoriasPostumas.titulo,
        status: StatusLeitura.lido,
        dataInicio: DateTime(2026, 9, 1),
        dataFim: DateTime(2026, 9, 20),
      ),
      ItemEstante(
        id: _novoId(),
        usuarioId: leitor.id,
        livroId: pequenoPrincipe.id,
        tituloLivro: pequenoPrincipe.titulo,
        status: StatusLeitura.queroLer,
      ),
      ItemEstante(
        id: _novoId(),
        usuarioId: leitor.id,
        livroId: hobbit.id,
        tituloLivro: hobbit.titulo,
        status: StatusLeitura.lendo,
        dataInicio: DateTime(2026, 11, 1),
      ),
    ]);
  }
}

class _ContaSimulada {
  final Usuario usuario;
  final String senha;

  _ContaSimulada(this.usuario, this.senha);
}
