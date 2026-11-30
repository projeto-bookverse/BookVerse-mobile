import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import '../utils/texto.dart';

/// Cinco estrelas tocáveis para escolher a nota de 1 a 5.
class SeletorEstrelas extends StatelessWidget {
  /// Nota escolhida; null enquanto a pessoa não tocou em nenhuma estrela.
  final int? nota;
  final ValueChanged<int> aoEscolher;

  const SeletorEstrelas({super.key, required this.nota, required this.aoEscolher});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var estrela = 1; estrela <= 5; estrela++)
          IconButton(
            key: Key('estrela_$estrela'),
            tooltip: '$estrela de 5',
            iconSize: 40,
            onPressed: () => aoEscolher(estrela),
            icon: Icon(
              estrela <= (nota ?? 0) ? Icons.star : Icons.star_border,
              color: Cores.marinho,
            ),
          ),
      ],
    );
  }
}

/// Estrelas só para exibir uma nota (sem toque). Aceita meia estrela, como em 4,5.
class EstrelasNota extends StatelessWidget {
  final double nota;
  final double tamanho;
  final Color cor;

  const EstrelasNota({
    super.key,
    required this.nota,
    this.tamanho = 16,
    this.cor = Cores.marinho,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${nota.toStringAsFixed(1)} de 5 estrelas',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var posicao = 1; posicao <= 5; posicao++)
            Icon(
              nota >= posicao
                  ? Icons.star_rounded
                  : nota >= posicao - 0.5
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              size: tamanho,
              color: cor,
            ),
        ],
      ),
    );
  }
}

/// Linha curta com a média e o total de avaliações: "★ 4,6 · 12 avaliações".
class NotaResumida extends StatelessWidget {
  final double media;
  final int total;
  final double tamanho;

  const NotaResumida({
    super.key,
    required this.media,
    required this.total,
    this.tamanho = 13,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) {
      return Text(
        'Sem avaliações ainda',
        style: TextStyle(fontSize: tamanho - 1, color: Cores.textoSuave),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: tamanho + 3, color: Cores.marinho),
        const SizedBox(width: 3),
        Text(
          Texto.nota(media),
          style: TextStyle(
            fontSize: tamanho,
            fontWeight: FontWeight.w700,
            color: Cores.texto,
          ),
        ),
        Flexible(
          child: Text(
            ' · $total ${total == 1 ? 'avaliação' : 'avaliações'}',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: tamanho - 1, color: Cores.textoSuave),
          ),
        ),
      ],
    );
  }
}
