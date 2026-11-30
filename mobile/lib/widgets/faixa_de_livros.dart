import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import '../utils/texto.dart';
import 'capa_livro.dart';

/// Um livro dentro de uma [FaixaDeLivros].
class LivroNaFaixa {
  final String titulo;
  final String? autor;
  final String? capaUrl;

  /// Linha pequena embaixo do título (autor, status de leitura...).
  final String detalhe;

  /// Média das notas; quando informada, aparece com uma estrela antes do [detalhe].
  final double? nota;
  final VoidCallback aoTocar;

  const LivroNaFaixa({
    required this.titulo,
    this.autor,
    this.capaUrl,
    required this.detalhe,
    this.nota,
    required this.aoTocar,
  });
}

/// Vitrine com título e capas que rolam para o lado, como nos apps de leitura.
class FaixaDeLivros extends StatelessWidget {
  final String titulo;
  final List<LivroNaFaixa> livros;

  /// "Ver tudo →" no canto direito do título; some quando é nulo.
  final VoidCallback? aoVerTudo;

  const FaixaDeLivros({
    super.key,
    required this.titulo,
    required this.livros,
    this.aoVerTudo,
  });

  static const double _larguraCapa = 112;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(child: Text(titulo, style: textos.titleLarge)),
              if (aoVerTudo != null)
                TextButton(
                  onPressed: aoVerTudo,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text('Ver tudo'), SizedBox(width: 4), Icon(Icons.arrow_forward, size: 18)],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _larguraCapa * 1.5 + 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: livros.length,
            separatorBuilder: (context, indice) => const SizedBox(width: 14),
            itemBuilder: (context, indice) => _item(livros[indice]),
          ),
        ),
      ],
    );
  }

  Widget _item(LivroNaFaixa livro) {
    return SizedBox(
      width: _larguraCapa,
      child: InkWell(
        onTap: livro.aoTocar,
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CapaLivro(
              url: livro.capaUrl,
              titulo: livro.titulo,
              autor: livro.autor,
              largura: _larguraCapa,
              altura: _larguraCapa * 1.5,
            ),
            const SizedBox(height: 8),
            Text(
              livro.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Cores.texto,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                if (livro.nota != null) ...[
                  const Icon(Icons.star_rounded, size: 14, color: Cores.marinho),
                  const SizedBox(width: 2),
                  Text(
                    '${Texto.nota(livro.nota!)} · ',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Cores.texto,
                    ),
                  ),
                ],
                Expanded(
                  child: Text(
                    livro.detalhe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Cores.textoSuave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
