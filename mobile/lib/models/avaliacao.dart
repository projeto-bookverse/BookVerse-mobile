/// Avaliação (nota e resenha) de um livro, no formato de `GET /livros/{id}/avaliacoes`.
class Avaliacao {
  final String id;
  final String usuarioId;
  final String nomeUsuario;
  final String livroId;

  /// Nota de 1 a 5 (número inteiro).
  final int nota;
  final String? textoResenha;

  /// `true` quando a resenha revela partes da história.
  final bool flagSpoiler;
  final DateTime? criadoEm;

  const Avaliacao({
    required this.id,
    required this.usuarioId,
    required this.nomeUsuario,
    required this.livroId,
    required this.nota,
    this.textoResenha,
    this.flagSpoiler = false,
    this.criadoEm,
  });

  factory Avaliacao.fromJson(Map<String, dynamic> json) {
    final criadoEm = json['criadoEm'];
    return Avaliacao(
      id: json['id'] as String,
      usuarioId: json['usuarioId'] as String,
      nomeUsuario: (json['nomeUsuario'] ?? 'Leitor') as String,
      livroId: json['livroId'] as String,
      nota: (json['nota'] as num).toInt(),
      textoResenha: json['textoResenha'] as String?,
      flagSpoiler: (json['flagSpoiler'] ?? false) as bool,
      criadoEm: criadoEm is String ? DateTime.tryParse(criadoEm) : null,
    );
  }
}
