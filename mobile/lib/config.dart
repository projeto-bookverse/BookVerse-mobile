/// Configurações do app, todas em um único lugar.
///
/// Os dois valores principais podem ser trocados aqui ou na hora de rodar o app,
/// sem editar código:
///
///     flutter run --dart-define=API_URL=http://192.168.0.10:8080
///     flutter run --dart-define=DADOS_SIMULADOS=true
class Config {
  /// Endereço da API REST do BookVerse.
  ///
  /// O padrão `10.0.2.2` é o endereço que o emulador Android usa para chegar ao
  /// `localhost` do computador. Num celular físico, use o IP do computador na rede
  /// (por exemplo `http://192.168.0.10:8080`).
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  /// `false`: todas as telas usam a API real (e o banco de verdade).
  /// `true`: o app usa dados simulados em memória e não chama a API.
  static const bool usarDadosSimulados = bool.fromEnvironment(
    'DADOS_SIMULADOS',
    defaultValue: false,
  );

  /// Tempo máximo de espera por uma resposta da API.
  static const Duration tempoLimite = Duration(seconds: 10);
}
