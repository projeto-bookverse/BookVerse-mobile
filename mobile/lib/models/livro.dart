/// Livro do catálogo, no formato de `GET /livros` e `GET /livros/{id}`.
class Livro {
  final String id;
  final String titulo;
  final String autor;
  final String genero;
  final String? isbn;
  final String? capaUrl;
  final String? sinopse;
  final int? anoPublicacao;
  final int? numPaginas;

  /// Média das notas, com uma casa decimal. É 0.0 quando ainda não há avaliações.
  final double mediaNotas;
  final int totalAvaliacoes;

  const Livro({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.genero,
    this.isbn,
    this.capaUrl,
    this.sinopse,
    this.anoPublicacao,
    this.numPaginas,
    this.mediaNotas = 0.0,
    this.totalAvaliacoes = 0,
  });

  factory Livro.fromJson(Map<String, dynamic> json) {
    return Livro(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      autor: json['autor'] as String,
      genero: json['genero'] as String,
      isbn: json['isbn'] as String?,
      capaUrl: json['capaUrl'] as String?,
      sinopse: json['sinopse'] as String?,
      anoPublicacao: json['anoPublicacao'] as int?,
      numPaginas: json['numPaginas'] as int?,
      mediaNotas: (json['mediaNotas'] as num?)?.toDouble() ?? 0.0,
      totalAvaliacoes: (json['totalAvaliacoes'] as num?)?.toInt() ?? 0,
    );
  }

  /// Cópia do livro com outra média e outro total de avaliações.
  Livro comMedia(double media, int total) {
    return Livro(
      id: id,
      titulo: titulo,
      autor: autor,
      genero: genero,
      isbn: isbn,
      capaUrl: capaUrl,
      sinopse: sinopse,
      anoPublicacao: anoPublicacao,
      numPaginas: numPaginas,
      mediaNotas: media,
      totalAvaliacoes: total,
    );
  }
}

/// Uma página do catálogo, no formato que a API devolve em `GET /livros`.
class PaginaDeLivros {
  final List<Livro> livros;

  /// Número da página, começando em 0.
  final int pagina;
  final int totalPaginas;
  final int totalItens;

  const PaginaDeLivros({
    required this.livros,
    required this.pagina,
    required this.totalPaginas,
    required this.totalItens,
  });

  factory PaginaDeLivros.fromJson(Map<String, dynamic> json) {
    final conteudo = json['conteudo'] as List<dynamic>;
    return PaginaDeLivros(
      livros: conteudo
          .map((item) => Livro.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagina: json['pagina'] as int,
      totalPaginas: json['totalPaginas'] as int,
      totalItens: (json['totalItens'] as num).toInt(),
    );
  }
}
