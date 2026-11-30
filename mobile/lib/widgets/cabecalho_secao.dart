import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Etiqueta pequena em maiúsculas com um traço antes ("— PARA QUEM VIVE ENTRE PÁGINAS").
class Etiqueta extends StatelessWidget {
  final String texto;
  final Color cor;

  const Etiqueta(this.texto, {super.key, this.cor = Cores.marinho});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 18, height: 1.5, color: cor),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            texto.toUpperCase(),
            style: TextStyle(
              color: cor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

/// Abertura de uma tela ou seção: etiqueta, título serifado e, se houver, uma descrição.
class CabecalhoSecao extends StatelessWidget {
  final String etiqueta;
  final String titulo;
  final String? descricao;

  /// Estilo do título; o padrão é o título grande serifado do tema.
  final TextStyle? estiloTitulo;

  const CabecalhoSecao({
    super.key,
    required this.etiqueta,
    required this.titulo,
    this.descricao,
    this.estiloTitulo,
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Etiqueta(etiqueta),
        const SizedBox(height: 12),
        Text(titulo, style: estiloTitulo ?? textos.headlineMedium),
        if (descricao != null) ...[
          const SizedBox(height: 8),
          Text(
            descricao!,
            style: textos.bodyLarge?.copyWith(color: Cores.textoSuave),
          ),
        ],
      ],
    );
  }
}
