import 'package:material_ui/material_ui.dart';

import '../models/livro.dart';
import '../services/api_service.dart';
import '../utils/texto.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/estados.dart';
import '../widgets/livro_card.dart';
import '../widgets/mensagens.dart';
import 'detalhe_livro_screen.dart';

/// Catálogo: lista os livros (`GET /livros`, paginado) em grade e permite buscar.
///
/// A API ainda não aceita busca por texto, então a busca e o filtro por gênero
/// são feitos no aparelho, sobre os livros já carregados.
class CatalogoScreen extends StatefulWidget {
  /// Volta para a aba anterior (quando a tela é uma aba da tela principal).
  /// Quando nulo, a seta de voltar é a padrão do Navigator.
  final VoidCallback? aoVoltar;

  const CatalogoScreen({super.key, this.aoVoltar});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final _busca = TextEditingController();
  List<Livro> _livros = [];

  /// Gênero escolhido nos filtros; null mostra todos.
  String? _genero;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _busca.addListener(() => setState(() {}));
    _carregar();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final livros = await ApiService.listarTodosOsLivros();
      if (!mounted) return;
      setState(() {
        _livros = livros;
        _erro = null;
        _carregando = false;
      });
    } catch (erro) {
      if (!mounted || tratarSessaoExpirada(context, erro)) return;
      setState(() {
        _erro = textoDoErro(erro);
        _carregando = false;
      });
    }
  }

  void _tentarNovamente() {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    _carregar();
  }

  /// Gêneros presentes no catálogo, em ordem alfabética.
  List<String> get _generos {
    final generos = _livros.map((livro) => livro.genero).toSet().toList();
    generos.sort();
    return generos;
  }

  /// Livros do gênero escolhido que combinam com a busca
  /// (sem diferenciar acentos e maiúsculas).
  List<Livro> get _filtrados {
    final termo = Texto.normalizar(_busca.text.trim());
    return _livros.where((livro) {
      if (_genero != null && livro.genero != _genero) return false;
      if (termo.isEmpty) return true;
      final textoDoLivro = Texto.normalizar(
        '${livro.titulo} ${livro.autor} ${livro.genero}',
      );
      return textoDoLivro.contains(termo);
    }).toList();
  }

  Future<void> _abrirDetalhe(Livro livro) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetalheLivroScreen(livroId: livro.id)),
    );
    // A média pode ter mudado se a pessoa avaliou o livro.
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.aoVoltar == null ? null : BackButton(onPressed: widget.aoVoltar),
        title: const Text('Explorar'),
      ),
      body: RefreshIndicator(
        onRefresh: _carregar,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              sliver: SliverToBoxAdapter(child: _cabecalho()),
            ),
            ..._conteudo(),
          ],
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const Key('campo_busca'),
          controller: _busca,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Livros, autores e gêneros',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _busca.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.clear),
                    onPressed: _busca.clear,
                  ),
          ),
        ),
        const SizedBox(height: 24),
        CabecalhoSecao(
          etiqueta: 'Catálogo',
          titulo: 'Encontre seu próximo livro favorito.',
          estiloTitulo: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        if (_livros.isNotEmpty)
          // Filtros por gênero numa faixa com rolagem horizontal.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: _genero == null,
                  onSelected: (_) => setState(() => _genero = null),
                ),
                for (final genero in _generos)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(genero),
                      selected: _genero == genero,
                      onSelected: (_) => setState(() => _genero = genero),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// O conteúdo abaixo do cabeçalho: um dos três estados ou a grade de livros.
  List<Widget> _conteudo() {
    Widget estado(Widget filho) {
      return SliverFillRemaining(hasScrollBody: false, child: filho);
    }

    if (_carregando) return [estado(const Carregando(texto: 'Carregando o catálogo...'))];
    if (_erro != null) {
      return [estado(MensagemDeErro(mensagem: _erro!, aoTentarNovamente: _tentarNovamente))];
    }
    if (_livros.isEmpty) {
      return [
        estado(
          const MensagemVazia(
            icone: Icons.library_books_outlined,
            mensagem: 'O catálogo ainda não tem livros.',
          ),
        ),
      ];
    }
    final livros = _filtrados;
    if (livros.isEmpty) {
      final termo = _busca.text.trim();
      return [
        estado(
          MensagemVazia(
            icone: Icons.search_off,
            mensagem: termo.isEmpty
                ? 'Nenhum livro do gênero "$_genero".'
                : 'Nenhum livro encontrado para "$termo".',
          ),
        ),
      ];
    }
    // Grade de duas colunas montada em linhas: cada linha cresce conforme o maior
    // título, então nada fica cortado.
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        sliver: SliverList.separated(
          itemCount: (livros.length / 2).ceil(),
          separatorBuilder: (context, linha) => const SizedBox(height: 28),
          itemBuilder: (context, linha) {
            final primeiro = livros[linha * 2];
            final temSegundo = linha * 2 + 1 < livros.length;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _cartao(primeiro)),
                const SizedBox(width: 16),
                Expanded(
                  child: temSegundo ? _cartao(livros[linha * 2 + 1]) : const SizedBox.shrink(),
                ),
              ],
            );
          },
        ),
      ),
    ];
  }

  Widget _cartao(Livro livro) {
    return LivroCard(
      key: Key('livro_${livro.id}'),
      livro: livro,
      aoTocar: () => _abrirDetalhe(livro),
    );
  }
}
