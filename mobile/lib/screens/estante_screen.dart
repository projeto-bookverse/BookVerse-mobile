import 'package:material_ui/material_ui.dart';

import '../models/item_estante.dart';
import '../models/livro.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../tema.dart';
import '../utils/datas.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/estados.dart';
import '../widgets/mensagens.dart';
import '../widgets/pilula_status.dart';
import 'catalogo_screen.dart';
import 'detalhe_livro_screen.dart';
import 'item_estante_form_screen.dart';

/// Minha estante: o CRUD principal do app.
///
/// - Consultar: `GET /usuarios/{id}/estante`, com filtro por status (feito no app).
/// - Adicionar: botão "Adicionar livro" → catálogo → detalhe → `POST /estantes`.
/// - Alterar: botão de lápis → formulário → `PUT /estantes/{id}`.
/// - Remover: botão de lixeira → confirmação → `DELETE /estantes/{id}`.
///
/// Depois de cada alteração a lista é consultada de novo na API.
class EstanteScreen extends StatefulWidget {
  /// Troca para a aba Explorar (onde se escolhe o livro). Quando nulo, abre o catálogo por cima.
  final VoidCallback? aoAbrirExplorar;

  /// Volta para a aba anterior (quando a tela é uma aba da tela principal).
  /// Quando nulo, a seta de voltar é a padrão do Navigator.
  final VoidCallback? aoVoltar;

  const EstanteScreen({super.key, this.aoAbrirExplorar, this.aoVoltar});

  @override
  State<EstanteScreen> createState() => _EstanteScreenState();
}

class _EstanteScreenState extends State<EstanteScreen> {
  List<ItemEstante> _itens = [];

  /// Catálogo, buscado uma vez só, para mostrar a capa e o autor de cada item
  /// (a resposta da estante na API ainda não traz esses dados).
  List<Livro>? _catalogo;

  /// Status escolhido no filtro; null mostra todos.
  StatusLeitura? _filtro;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final itens = await ApiService.listarMinhaEstante();
      try {
        _catalogo ??= await ApiService.listarTodosOsLivros();
      } on ApiException catch (erro) {
        // Sem o catálogo a estante funciona do mesmo jeito, só sem as capas.
        if (erro.status == 401) rethrow;
      }
      if (!mounted) return;
      setState(() {
        _itens = completarComCatalogo(itens, _catalogo ?? []);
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

  List<ItemEstante> get _visiveis {
    if (_filtro == null) return _itens;
    return _itens.where((item) => item.status == _filtro).toList();
  }

  int _quantidade(StatusLeitura status) {
    return _itens.where((item) => item.status == status).length;
  }

  /// Create: a inclusão começa em Explorar, onde a pessoa escolhe o livro.
  Future<void> _adicionar() async {
    final trocarAba = widget.aoAbrirExplorar;
    if (trocarAba != null) {
      trocarAba();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CatalogoScreen()),
    );
    _carregar();
  }

  /// Update: abre o formulário com o status e as datas atuais.
  Future<void> _alterar(ItemEstante item) async {
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ItemEstanteFormScreen.alterar(item: item)),
    );
    if (mudou == true) _carregar();
  }

  /// Delete: pede confirmação antes de remover.
  Future<void> _remover(ItemEstante item) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Remover da estante?'),
        content: Text('"${item.tituloLivro}" vai sair da sua estante.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar_remocao'),
            style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await ApiService.removerItemDaEstante(item.id);
      if (!mounted) return;
      mostrarSucesso(context, '"${item.tituloLivro}" foi removido da estante.');
      _carregar();
    } catch (erro) {
      if (!mounted) return;
      mostrarErro(context, erro);
    }
  }

  Future<void> _verLivro(ItemEstante item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetalheLivroScreen(livroId: item.livroId)),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.aoVoltar == null ? null : BackButton(onPressed: widget.aoVoltar),
        title: const Text('Minha estante'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('botao_adicionar_livro'),
        onPressed: _adicionar,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar livro'),
      ),
      body: _corpo(),
    );
  }

  Widget _corpo() {
    if (_carregando) return const Carregando(texto: 'Carregando sua estante...');
    if (_erro != null) {
      return MensagemDeErro(mensagem: _erro!, aoTentarNovamente: _tentarNovamente);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: CabecalhoSecao(
            etiqueta: 'Sua biblioteca pessoal',
            titulo: 'Cada capítulo da sua vida, guardado aqui.',
            estiloTitulo: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        _filtros(),
        const SizedBox(height: 8),
        Expanded(child: _lista()),
      ],
    );
  }

  Widget _filtros() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          ChoiceChip(
            label: Text('Todos (${_itens.length})'),
            selected: _filtro == null,
            onSelected: (_) => setState(() => _filtro = null),
          ),
          for (final status in StatusLeitura.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text('${status.rotulo} (${_quantidade(status)})'),
                selected: _filtro == status,
                onSelected: (_) => setState(() => _filtro = status),
              ),
            ),
        ],
      ),
    );
  }

  Widget _lista() {
    if (_itens.isEmpty) {
      return MensagemVazia(
        icone: Icons.collections_bookmark_outlined,
        mensagem: 'Sua estante está vazia.\nAdicione livros a partir do catálogo.',
        rotuloAcao: 'Explorar livros',
        aoAgir: _adicionar,
      );
    }
    final itens = _visiveis;
    if (itens.isEmpty) {
      return MensagemVazia(
        icone: Icons.filter_list_off,
        mensagem: 'Nenhum livro com o status "${_filtro!.rotulo}".',
      );
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        // Espaço no fim para o botão flutuante não cobrir o último item.
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        itemCount: itens.length,
        separatorBuilder: (context, indice) => const SizedBox(height: 12),
        itemBuilder: (context, indice) {
          final item = itens[indice];
          return _CartaoItemEstante(
            item: item,
            aoTocar: () => _verLivro(item),
            aoAlterar: () => _alterar(item),
            aoRemover: () => _remover(item),
          );
        },
      ),
    );
  }
}

class _CartaoItemEstante extends StatelessWidget {
  final ItemEstante item;
  final VoidCallback aoTocar;
  final VoidCallback aoAlterar;
  final VoidCallback aoRemover;

  const _CartaoItemEstante({
    required this.item,
    required this.aoTocar,
    required this.aoAlterar,
    required this.aoRemover,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CapaLivro(
                url: item.capaUrl,
                titulo: item.tituloLivro,
                autor: item.autorLivro,
                largura: 52,
                altura: 78,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.tituloLivro, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    PilulaStatus(item.status),
                    const SizedBox(height: 8),
                    Text(Datas.periodo(item.dataInicio, item.dataFim), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    key: Key('alterar_${item.id}'),
                    tooltip: 'Alterar status e datas',
                    icon: const Icon(Icons.edit_outlined, color: Cores.marinho),
                    onPressed: aoAlterar,
                  ),
                  IconButton(
                    key: Key('remover_${item.id}'),
                    tooltip: 'Remover da estante',
                    icon: const Icon(Icons.delete_outline, color: Cores.textoSuave),
                    onPressed: aoRemover,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
