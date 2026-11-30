import '../models/usuario.dart';

/// Quem está usando o app agora.
///
/// Fica só na memória: ao fechar o app, é preciso entrar de novo.
/// O token vale 2 horas; depois disso a API responde 401 e o app volta para o login.
class Sessao {
  static String? token;
  static Usuario? usuario;

  static bool get ativa => token != null && usuario != null;

  static void iniciar(String novoToken, Usuario novoUsuario) {
    token = novoToken;
    usuario = novoUsuario;
  }

  static void encerrar() {
    token = null;
    usuario = null;
  }
}
