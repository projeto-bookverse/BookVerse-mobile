import 'package:material_ui/material_ui.dart';

import '../models/livro.dart';
import '../tema.dart';
import 'capa_livro.dart';
import 'seletor_estrelas.dart';

/// Livro na grade do catálogo, como no protótipo: capa grande, título, autor e nota.
class LivroCard extends StatelessWidget {
  final Livro livro;
  final VoidCallback aoTocar;

  const LivroCard({super.key, required this.livro, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: CapaLivro(url: livro.capaUrl, titulo: livro.titulo, autor: livro.autor),
          ),
          const SizedBox(height: 10),
          Text(
            livro.titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Cores.texto,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            livro.autor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: Cores.textoSuave),
          ),
          const SizedBox(height: 4),
          NotaResumida(media: livro.mediaNotas, total: livro.totalAvaliacoes),
        ],
      ),
    );
  }
}
