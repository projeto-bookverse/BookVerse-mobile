import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Capa do livro.
///
/// Mostra a imagem de [url] quando ela carrega. Enquanto isso, ou se não houver
/// imagem, desenha uma capa no estilo do protótipo: faixa colorida com o autor
/// em maiúsculas e o título serifado e, embaixo, uma ilustração emoldurada.
/// Capas pequenas mostram só a inicial do título.
class CapaLivro extends StatelessWidget {
  final String? url;
  final String titulo;
  final String? autor;

  /// Tamanho fixo. Quando nulo, a capa ocupa o espaço que o pai der.
  final double? largura;
  final double? altura;

  const CapaLivro({
    super.key,
    required this.url,
    required this.titulo,
    this.autor,
    this.largura,
    this.altura,
  });

  @override
  Widget build(BuildContext context) {
    final endereco = url;
    return Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _CapaDesenhada(titulo: titulo, autor: autor),
            if (endereco != null && endereco.isNotEmpty)
              Image.network(
                endereco,
                fit: BoxFit.cover,
                // No navegador, usa a tag <img> quando o site da capa não libera o acesso direto.
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (context, erro, pilha) => const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoresCapa {
  final Color fundo;
  final Color texto;
  final IconData ilustracao;

  const _CoresCapa(this.fundo, this.texto, this.ilustracao);
}

/// Paleta das capas do protótipo: terracota, marinho, sálvia, mostarda, rosa e azul.
const List<_CoresCapa> _paleta = [
  _CoresCapa(Color(0xFFC9573A), Color(0xFFFFF3EA), Icons.wb_twilight),
  _CoresCapa(Color(0xFF22334D), Color(0xFFF3E7C3), Icons.auto_awesome),
  _CoresCapa(Color(0xFFD3DBCD), Color(0xFF2E4636), Icons.local_florist_outlined),
  _CoresCapa(Color(0xFFD6A84F), Color(0xFF3A2C10), Icons.waves),
  _CoresCapa(Color(0xFFE2BDBA), Color(0xFF5B2F2F), Icons.favorite_border),
  _CoresCapa(Color(0xFF3C5674), Color(0xFFF1F4F8), Icons.landscape_outlined),
];

class _CapaDesenhada extends StatelessWidget {
  final String titulo;
  final String? autor;

  const _CapaDesenhada({required this.titulo, this.autor});

  /// O mesmo título sempre recebe a mesma cor e a mesma ilustração.
  _CoresCapa get _cores {
    var codigo = 7;
    for (final letra in titulo.codeUnits) {
      codigo = (codigo * 31 + letra) % 1000003;
    }
    return _paleta[codigo % _paleta.length];
  }

  @override
  Widget build(BuildContext context) {
    final cores = _cores;
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = limites.maxWidth;
        if (largura < 80) return _miniatura(cores, largura);

        // Parte de baixo: um tom bem mais claro da cor da capa.
        final fundoClaro = Color.lerp(cores.fundo, Colors.white, 0.72)!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 9,
              child: ColoredBox(
                color: cores.fundo,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    largura * 0.08,
                    largura * 0.08,
                    largura * 0.08,
                    largura * 0.04,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (autor != null)
                        Text(
                          autor!.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: largura * 0.048,
                            letterSpacing: 0.6,
                            color: cores.texto.withValues(alpha: 0.85),
                          ),
                        ),
                      SizedBox(height: largura * 0.04),
                      Flexible(
                        child: Text(
                          titulo,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: Fontes.serifa,
                            fontSize: largura * 0.125,
                            height: 1.05,
                            color: cores.texto,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 11,
              child: ColoredBox(
                color: fundoClaro,
                child: Center(
                  // "Quadro" com a ilustração, como as imagens emolduradas do protótipo.
                  child: Container(
                    width: largura * 0.48,
                    height: largura * 0.6,
                    decoration: BoxDecoration(
                      color: Color.lerp(cores.fundo, Colors.white, 0.35),
                      border: Border.all(color: Colors.white, width: largura * 0.025),
                      boxShadow: const [
                        BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Icon(
                      cores.ilustracao,
                      size: largura * 0.22,
                      color: cores.texto.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _miniatura(_CoresCapa cores, double largura) {
    return ColoredBox(
      color: cores.fundo,
      child: Center(
        child: Text(
          titulo.isEmpty ? '?' : titulo.characters.first.toUpperCase(),
          style: TextStyle(
            fontFamily: Fontes.serifa,
            fontSize: largura * 0.5,
            color: cores.texto,
          ),
        ),
      ),
    );
  }
}
