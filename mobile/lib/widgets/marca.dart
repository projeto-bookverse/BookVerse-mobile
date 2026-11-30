import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Logo do BookVerse: ícone de livro e o nome em minúsculas, como no protótipo.
class LogoBookVerse extends StatelessWidget {
  final double tamanho;

  const LogoBookVerse({super.key, this.tamanho = 22});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.menu_book, color: Cores.marinho, size: tamanho * 1.25),
        const SizedBox(width: 6),
        Text(
          'bookverse',
          style: TextStyle(
            color: Cores.marinho,
            fontSize: tamanho,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
      ],
    );
  }
}
