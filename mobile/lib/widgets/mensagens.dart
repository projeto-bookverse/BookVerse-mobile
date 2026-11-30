import 'package:material_ui/material_ui.dart';

import '../screens/login_screen.dart';
import '../services/api_exception.dart';
import '../services/sessao.dart';

/// Texto do erro para mostrar ao usuário.
///
/// Erros da API já trazem a mensagem do campo `detail`; qualquer outro erro
/// vira uma mensagem genérica (e o detalhe técnico vai para o console).
String textoDoErro(Object erro) {
  if (erro is ApiException) return erro.mensagem;
  debugPrint('Erro inesperado: $erro');
  return 'Algo deu errado. Tente novamente.';
}

/// Quando a API responde 401 com alguém logado, o token venceu (ele vale 2 horas).
/// Encerra a sessão, volta para o login e devolve `true`.
bool tratarSessaoExpirada(BuildContext context, Object erro) {
  if (erro is! ApiException || erro.status != 401 || !Sessao.ativa) {
    return false;
  }
  Sessao.encerrar();
  final mensageiro = ScaffoldMessenger.of(context);
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (rota) => false,
  );
  mensageiro.showSnackBar(
    const SnackBar(content: Text('Sua sessão expirou. Entre novamente.')),
  );
  return true;
}

/// Mostra num SnackBar o erro de uma ação (entrar, salvar, remover...).
void mostrarErro(BuildContext context, Object erro) {
  if (tratarSessaoExpirada(context, erro)) return;
  final cores = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          textoDoErro(erro),
          style: TextStyle(color: cores.onError),
        ),
        backgroundColor: cores.error,
      ),
    );
}

/// Mostra num SnackBar a confirmação de uma ação que deu certo.
void mostrarSucesso(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}
