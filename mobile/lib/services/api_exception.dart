/// Erro de uma chamada à API, já com a mensagem para mostrar ao usuário.
class ApiException implements Exception {
  /// Código HTTP da resposta (400, 401, 403, 404, 409...).
  /// É 0 quando nem foi possível falar com a API (sem rede, API desligada).
  final int status;

  /// Mensagem para o usuário. Nos erros da API, vem do campo `detail`
  /// da resposta (formato Problem Details).
  final String mensagem;

  const ApiException(this.status, this.mensagem);

  @override
  String toString() => mensagem;
}
