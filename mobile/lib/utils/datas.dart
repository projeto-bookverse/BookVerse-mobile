/// Conversão de datas entre o formato da API (ano-mês-dia) e o da tela (dia/mês/ano).
class Datas {
  /// 19 de novembro de 2026 → `"2026-11-19"`, o formato do contrato da API.
  static String paraApi(DateTime data) {
    final ano = data.year.toString().padLeft(4, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');
    return '$ano-$mes-$dia';
  }

  /// `"2026-11-19"` → DateTime. Devolve null quando a API manda a data vazia.
  static DateTime? daApi(Object? valor) {
    if (valor is! String || valor.isEmpty) return null;
    return DateTime.tryParse(valor);
  }

  /// 19 de novembro de 2026 → `"19/11/2026"`. Mostra um travessão quando não há data.
  static String paraTela(DateTime? data) {
    if (data == null) return '—';
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  /// Período de leitura para mostrar na tela: "Início: 01/11/2026 · Fim: —" ou "Sem datas".
  static String periodo(DateTime? inicio, DateTime? fim) {
    if (inicio == null && fim == null) return 'Sem datas';
    return 'Início: ${paraTela(inicio)} · Fim: ${paraTela(fim)}';
  }

  /// Data de hoje, sem as horas.
  static DateTime hoje() {
    final agora = DateTime.now();
    return DateTime(agora.year, agora.month, agora.day);
  }
}
