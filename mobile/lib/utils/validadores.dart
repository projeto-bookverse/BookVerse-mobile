import '../models/item_estante.dart';
import 'datas.dart';

/// Regras de validação dos formulários.
///
/// Cada função devolve a mensagem de erro, ou `null` quando o valor está certo,
/// que é o formato esperado pelo `validator` dos campos do Flutter.
/// As regras são as mesmas da API: assim o usuário vê o erro antes de enviar.
class Validadores {
  static const int tamanhoMaximoNome = 150;
  static const int tamanhoMaximoEmail = 150;
  static const int tamanhoMinimoSenha = 8;
  static const int tamanhoMaximoResenha = 5000;

  static final RegExp _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? nome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.isEmpty) return 'Informe seu nome.';
    if (nome.length > tamanhoMaximoNome) {
      return 'O nome deve ter no máximo $tamanhoMaximoNome caracteres.';
    }
    return null;
  }

  static String? email(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) return 'Informe seu e-mail.';
    if (email.length > tamanhoMaximoEmail) {
      return 'O e-mail deve ter no máximo $tamanhoMaximoEmail caracteres.';
    }
    if (!_formatoEmail.hasMatch(email)) return 'Digite um e-mail válido.';
    return null;
  }

  /// No login basta a senha estar preenchida: quem confere é a API.
  static String? senhaLogin(String? valor) {
    if (valor == null || valor.isEmpty) return 'Informe sua senha.';
    return null;
  }

  static String? senhaCadastro(String? valor) {
    if (valor == null || valor.isEmpty) return 'Crie uma senha.';
    if (valor.length < tamanhoMinimoSenha) {
      return 'A senha deve ter pelo menos $tamanhoMinimoSenha caracteres.';
    }
    return null;
  }

  static String? confirmacaoSenha(String? valor, String senha) {
    if (valor == null || valor.isEmpty) return 'Repita a senha.';
    if (valor != senha) return 'As senhas não são iguais.';
    return null;
  }

  static String? dataNascimento(DateTime? data) {
    if (data == null) return 'Informe a data de nascimento.';
    if (data.isAfter(Datas.hoje())) {
      return 'A data de nascimento não pode estar no futuro.';
    }
    return null;
  }

  /// A nota é um número inteiro de 1 a 5 (a API e o banco recusam outros valores).
  static String? nota(int? nota) {
    if (nota == null || nota < 1 || nota > 5) return 'Escolha uma nota de 1 a 5.';
    return null;
  }

  static String? statusLeitura(StatusLeitura? status) {
    if (status == null) return 'Escolha o status de leitura.';
    return null;
  }

  /// As datas são opcionais, mas a de fim não pode vir antes da de início.
  static String? datasLeitura(DateTime? inicio, DateTime? fim) {
    if (inicio != null && fim != null && fim.isBefore(inicio)) {
      return 'A data de fim não pode ser anterior à data de início.';
    }
    return null;
  }
}
