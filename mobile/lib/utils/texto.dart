/// Pequenas funções de texto usadas em mais de uma tela.
class Texto {
  static const _comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const _semAcento = 'aaaaaeeeeiiiiooooouuuucn';

  /// Deixa o texto em minúsculas e sem acentos, para a busca achar
  /// "Sertão" quando a pessoa digita "sertao".
  static String normalizar(String texto) {
    final resultado = StringBuffer();
    for (final letra in texto.toLowerCase().split('')) {
      final posicao = _comAcento.indexOf(letra);
      resultado.write(posicao >= 0 ? _semAcento[posicao] : letra);
    }
    return resultado.toString();
  }

  /// 4.25 → `"4,3"`: nota com uma casa decimal e vírgula.
  static String nota(double valor) {
    return valor.toStringAsFixed(1).replaceAll('.', ',');
  }
}
