import 'package:material_ui/material_ui.dart';

import '../models/avaliacao.dart';
import '../models/item_estante.dart';
import '../models/livro.dart';
import '../services/api_service.dart';
import '../services/sessao.dart';
import '../tema.dart';
import '../utils/datas.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/estados.dart';
import '../widgets/mensagens.dart';
import '../widgets/pilula_status.dart';
import '../widgets/seletor_estrelas.dart';
import 'avaliar_screen.dart';
import 'item_estante_form_screen.dart';

/// Detalhes de um livro: capa, sinopse, média, resenhas e os botões
/// "Adicionar à estante" e "Avaliar".
///
/// Usa `GET /livros/{id}` e `GET /livros/{id}/avaliacoes`.
class DetalheLivroScreen extends StatefulWidget {
  final String livroId;

  const DetalheLivroScreen({super.key, required this.livroId});

  @override
  State<DetalheLivroScreen> createState() => _DetalheLivroScreenState();
}

class _DetalheLivroScreenState extends State<DetalheLivroScreen> {
  Livro? _livro;
  List<Avaliacao> _avaliacoes = [];

  /// O item da estante deste livro, se ele já estiver na estante de quem está logado.
  ItemEstante? _itemNaEstante;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final livro = await ApiService.buscarLivro(widget.livroId);
      final avaliacoes = await ApiService.listarAvaliacoesDoLivro(widget.livroId);
      final estante = await ApiService.listarMinhaEstante();
      ItemEstante? itemNaEstante;
      for (final item in estante) {
        if (item.livroId == widget.livroId) itemNaEstante = item.comDadosDoLivro(livro);
      }
      if (!mounted) return;
      setState(() {
        _livro = livro;
        _avaliacoes = avaliacoes;
        _itemNaEstante = itemNaEstante;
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

  /// A avaliação de quem está logado, se já existir (cada leitor avalia um livro uma vez).
  Avaliacao? get _minhaAvaliacao {
    final meuId = Sessao.usuario?.id;
    for (final avaliacao in _avaliacoes) {
      if (avaliacao.usuarioId == meuId) return avaliacao;
    }
    return null;
  }

  /// Create: o livro ainda não está na estante.
  Future<void> _adicionarNaEstante() async {
    final livro = _livro!;
    final adicionou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ItemEstanteFormScreen.adicionar(
          livroId: livro.id,
          tituloLivro: livro.titulo,
          capaUrl: livro.capaUrl,
        ),
      ),
    );
    // Recarrega para trocar o botão "Adicionar" pelo quadro "Na sua estante".
    if (adicionou == true) _carregar();
  }

  /// Update: o livro já está na estante; abre o formulário com o status e as datas atuais.
  Future<void> _alterarLeitura() async {
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ItemEstanteFormScreen.alterar(item: _itemNaEstante!)),
    );
    if (mudou == true) _carregar();
  }

  /// Delete: tira o livro da estante, depois de confirmar.
  Future<void> _removerDaEstante() async {
    final item = _itemNaEstante!;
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

  Future<void> _avaliar() async {
    final livro = _livro!;
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AvaliarScreen(
          livroId: livro.id,
          tituloLivro: livro.titulo,
          capaUrl: livro.capaUrl,
          avaliacaoExistente: _minhaAvaliacao,
        ),
      ),
    );
    if (mudou == true) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Cores.fundoSecao),
      body: _corpo(),
    );
  }

  Widget _corpo() {
    if (_carregando) return const Carregando(texto: 'Carregando o livro...');
    if (_erro != null) {
      return MensagemDeErro(mensagem: _erro!, aoTentarNovamente: _tentarNovamente);
    }

    final livro = _livro!;
    final minha = _minhaAvaliacao;
    final textos = Theme.of(context).textTheme;
    final sinopse = livro.sinopse?.trim() ?? '';
    final detalhes = [
      if (livro.anoPublicacao != null) '${livro.anoPublicacao}',
      if (livro.numPaginas != null) '${livro.numPaginas} páginas',
    ].join(' · ');

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        children: [
          Container(
            color: Cores.fundoSecao,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Center(
              child: CapaLivro(
                url: livro.capaUrl,
                titulo: livro.titulo,
                autor: livro.autor,
                largura: 150,
                altura: 225,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Etiqueta(livro.genero),
                const SizedBox(height: 10),
                Text(livro.titulo, style: textos.headlineMedium),
                const SizedBox(height: 6),
                Text(livro.autor, style: textos.bodyLarge?.copyWith(color: Cores.textoSuave)),
                const SizedBox(height: 14),
                NotaResumida(
                  media: livro.mediaNotas,
                  total: livro.totalAvaliacoes,
                  tamanho: 15,
                ),
                if (detalhes.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(detalhes, style: textos.bodySmall),
                ],
                const SizedBox(height: 24),
                if (_itemNaEstante == null)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('botao_adicionar_estante'),
                      onPressed: _adicionarNaEstante,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Adicionar à estante'),
                    ),
                  )
                else
                  _QuadroNaEstante(
                    item: _itemNaEstante!,
                    aoAlterar: _alterarLeitura,
                    aoRemover: _removerDaEstante,
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('botao_avaliar'),
                    onPressed: _avaliar,
                    icon: Icon(minha == null ? Icons.star_border : Icons.edit_outlined),
                    label: Text(minha == null ? 'Avaliar' : 'Editar minha avaliação'),
                  ),
                ),
                if (sinopse.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  const Etiqueta('Sinopse'),
                  const SizedBox(height: 12),
                  Text(sinopse, style: textos.bodyLarge),
                ],
              ],
            ),
          ),
          Container(
            color: Cores.fundoSecao,
            margin: const EdgeInsets.only(top: 24),
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CabecalhoSecao(
                  etiqueta: 'Histórias que continuam aqui',
                  titulo: 'O que fica depois da última página.',
                  estiloTitulo: textos.headlineSmall,
                  descricao: _avaliacoes.length == 1
                      ? '1 resenha de leitor'
                      : '${_avaliacoes.length} resenhas de leitores',
                ),
                const SizedBox(height: 20),
                if (_avaliacoes.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Ninguém avaliou este livro ainda. Que tal ser a primeira pessoa?',
                        style: textos.bodyMedium,
                      ),
                    ),
                  ),
                for (final avaliacao in _avaliacoes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CartaoResenha(
                      avaliacao: avaliacao,
                      ehMinha: avaliacao.usuarioId == Sessao.usuario?.id,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mostrado no lugar do botão "Adicionar" quando o livro já está na estante:
/// o status, as datas e os botões para alterar ou remover.
class _QuadroNaEstante extends StatelessWidget {
  final ItemEstante item;
  final VoidCallback aoAlterar;
  final VoidCallback aoRemover;

  const _QuadroNaEstante({
    required this.item,
    required this.aoAlterar,
    required this.aoRemover,
  });

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bookmark, size: 18, color: Cores.marinho),
                const SizedBox(width: 8),
                Text('Na sua estante', style: textos.titleSmall),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PilulaStatus(item.status),
                Text(Datas.periodo(item.dataInicio, item.dataFim), style: textos.bodySmall),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('botao_alterar_estante'),
                    onPressed: aoAlterar,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Alterar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('botao_remover_estante'),
                    onPressed: aoRemover,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Cores.erro,
                      side: const BorderSide(color: Color(0xFFE8C4C1)),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Remover'),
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

/// Uma resenha, como nos cartões do protótipo. Se tiver spoiler, o texto fica
/// escondido até a pessoa tocar em "Mostrar".
class _CartaoResenha extends StatefulWidget {
  final Avaliacao avaliacao;
  final bool ehMinha;

  const _CartaoResenha({required this.avaliacao, required this.ehMinha});

  @override
  State<_CartaoResenha> createState() => _CartaoResenhaState();
}

class _CartaoResenhaState extends State<_CartaoResenha> {
  bool _mostrarSpoiler = false;

  static const List<Color> _coresAvatar = [
    Color(0xFFC9573A),
    Color(0xFF3C5674),
    Color(0xFF6B8F71),
    Color(0xFFB0853A),
    Color(0xFF8A5A7A),
  ];

  @override
  Widget build(BuildContext context) {
    final avaliacao = widget.avaliacao;
    final textos = Theme.of(context).textTheme;
    final resenha = avaliacao.textoResenha?.trim() ?? '';
    final esconderTexto = avaliacao.flagSpoiler && !_mostrarSpoiler;
    final nome = avaliacao.nomeUsuario;
    final corAvatar = _coresAvatar[nome.length % _coresAvatar.length];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: corAvatar,
                  child: Text(
                    nome.isEmpty ? '?' : nome.characters.first.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nome, style: textos.titleSmall),
                      Text(
                        widget.ehMinha ? 'Sua avaliação' : 'avaliou este livro',
                        style: textos.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (avaliacao.criadoEm != null)
                  Text(Datas.paraTela(avaliacao.criadoEm), style: textos.bodySmall),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                EstrelasNota(nota: avaliacao.nota.toDouble(), tamanho: 18),
                const SizedBox(width: 10),
                Text(
                  avaliacao.flagSpoiler ? 'CONTÉM SPOILER' : 'SEM SPOILERS',
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.0,
                    color: Cores.textoSuave,
                  ),
                ),
              ],
            ),
            if (resenha.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (esconderTexto)
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                  decoration: BoxDecoration(
                    color: Cores.fundo,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.visibility_off_outlined, size: 18, color: Cores.textoSuave),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Esta resenha contém spoiler.')),
                      TextButton(
                        onPressed: () => setState(() => _mostrarSpoiler = true),
                        child: const Text('Mostrar'),
                      ),
                    ],
                  ),
                )
              else
                Text(resenha, style: textos.bodyLarge),
            ],
          ],
        ),
      ),
    );
  }
}
