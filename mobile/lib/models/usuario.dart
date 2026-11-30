/// Usuário que entrou no app.
///
/// Vem da resposta do login (`POST /autenticacao/login`), no campo `usuario`.
class Usuario {
  final String id;
  final String nome;
  final String email;

  /// `LEITOR` ou `ADMIN`. O app mobile é sempre usado por leitores.
  final String tipoConta;

  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipoConta,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as String,
      nome: json['nome'] as String,
      email: (json['email'] ?? '') as String,
      tipoConta: (json['tipoConta'] ?? 'LEITOR') as String,
    );
  }
}
