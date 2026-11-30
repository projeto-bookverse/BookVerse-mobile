import 'package:material_ui/material_ui.dart';

import '../models/avaliacao.dart';
import '../models/item_estante.dart';
import '../models/livro.dart';
import '../services/api_service.dart';
import '../services/sessao.dart';
import '../tema.dart';
import '../utils/datas.dart';
import '../utils/texto.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/estados.dart';
import '../widgets/faixa_de_livros.dart';
import '../widgets/marca.dart';
import '../widgets/mensagens.dart';
import 'catalogo_screen.dart';
import 'detalhe_livro_screen.dart';
import 'estante_screen.dart';
import 'login_screen.dart';

/// Aba Início: resumo da leitura, "Continue lendo" e vitrines de capas.
///
/// Usa `GET /usuarios/{id}/estante`, `GET /usuarios/{id}/avaliacoes` e `GET /livros`.
/// A API ainda não tem um endpoint de resumo, então os números são calculados aqui.
class InicioScreen extends StatefulWidget {
  /// Troca para a aba Explorar ou Estante. Quando nulo, abre a tela por cima.
  final VoidCallback? aoAbrirExplorar;
  final VoidCallback? aoAbrirEstante;

  const InicioScreen({super.key, this.aoAbrirExplorar, this.aoAbrirEstante});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  List<ItemEstante> _estante = [];
  List<Avaliacao> _avaliacoes = [];
  List<Livro> _catalogo = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final estante = await ApiService.listarMinhaEstante();
      final avaliacoes = await ApiService.listarMinhasAvaliacoes();
      final catalogo = await ApiService.listarTodosOsLivros();
      if (!mounted) return;
      setState(() {
        // A estante da API não traz a capa: completamos com o catálogo.
        _estante = completarComCatalogo(estante, catalogo);
        _avaliacoes = avaliacoes;
        _catalogo = catalogo;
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

  Future<void> _abrirExplorar() async {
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

  Future<void> _abrirEstante() async {
    final trocarAba = widget.aoAbrirEstante;
    if (trocarAba != null) {
      trocarAba();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EstanteScreen()),
    );
    _carregar();
  }

  Future<void> _abrirLivro(String livroId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetalheLivroScreen(livroId: livroId)),
    );
    _carregar();
  }

  void _sair() {
    ApiService.sair();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (rota) => false,
    );
  }

  int _quantidade(StatusLeitura status) {
    return _estante.where((item) => item.status == status).length;
  }

  /// O primeiro livro com status "Lendo", para o cartão "Continue lendo".
  ItemEstante? get _lendoAgora {
    for (final item in _estante) {
      if (item.status == StatusLeitura.lendo) return item;
    }
    return null;
  }

  /// Livros com avaliações, da maior para a menor média (desempate pelo total).
  List<Livro> get _maisBemAvaliados {
    final avaliados = _catalogo.where((livro) => livro.totalAvaliacoes > 0).toList();
    avaliados.sort((a, b) {
      final porMedia = b.mediaNotas.compareTo(a.mediaNotas);
      return porMedia != 0 ? porMedia : b.totalAvaliacoes.compareTo(a.totalAvaliacoes);
    });
    return avaliados.take(10).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LogoBookVerse(),
        actions: [
          IconButton(tooltip: 'Sair', icon: const Icon(Icons.logout), onPressed: _sair),
        ],
      ),
      body: _corpo(),
    );
  }

  Widget _corpo() {
    if (_carregando) return const Carregando(texto: 'Carregando seu resumo...');
    if (_erro != null) {
      return MensagemDeErro(mensagem: _erro!, aoTentarNovamente: _tentarNovamente);
    }

    final textos = Theme.of(context).textTheme;
    final primeiroNome = (Sessao.usuario?.nome ?? '').split(' ').first;
    final media = _avaliacoes.isEmpty
        ? null
        : _avaliacoes.map((a) => a.nota).reduce((a, b) => a + b) / _avaliacoes.length;
    final lendoAgora = _lendoAgora;
    final destaques = _maisBemAvaliados;
    // Sem nenhuma avaliação no catálogo, a vitrine mostra os primeiros livros.
    final vitrine = destaques.isNotEmpty ? destaques : _catalogo.take(10).toList();

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Etiqueta('Seu resumo de leitura'),
                const SizedBox(height: 12),
                Text(
                  primeiroNome.isEmpty ? 'Olá!' : 'Olá, $primeiroNome',
                  style: textos.displaySmall,
                ),
                const SizedBox(height: 20),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _CartaoResumo(
                          valor: '${_quantidade(StatusLeitura.lido)}',
                          rotulo: 'Lidos',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CartaoResumo(
                          valor: '${_quantidade(StatusLeitura.lendo)}',
                          rotulo: 'Lendo',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CartaoResumo(
                          valor: media == null ? '—' : Texto.nota(media),
                          rotulo: 'Média das notas',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (lendoAgora != null)
                  _CartaoContinueLendo(
                    item: lendoAgora,
                    aoAbrirLivro: () => _abrirLivro(lendoAgora.livroId),
                    aoAbrirEstante: _abrirEstante,
                  )
                else if (_estante.isEmpty)
                  _CartaoEstanteVazia(aoExplorar: _abrirExplorar),
              ],
            ),
          ),
          if (_estante.isNotEmpty) ...[
            const SizedBox(height: 28),
            FaixaDeLivros(
              titulo: 'Na sua estante',
              aoVerTudo: _abrirEstante,
              livros: [
                for (final item in _estante)
                  LivroNaFaixa(
                    titulo: item.tituloLivro,
                    autor: item.autorLivro,
                    capaUrl: item.capaUrl,
                    detalhe: item.status.rotulo,
                    aoTocar: () => _abrirLivro(item.livroId),
                  ),
              ],
            ),
          ],
          if (vitrine.isNotEmpty) ...[
            const SizedBox(height: 24),
            FaixaDeLivros(
              titulo: destaques.isNotEmpty ? 'Mais bem avaliados' : 'Para começar',
              aoVerTudo: _abrirExplorar,
              livros: [
                for (final livro in vitrine)
                  LivroNaFaixa(
                    titulo: livro.titulo,
                    autor: livro.autor,
                    capaUrl: livro.capaUrl,
                    detalhe: livro.autor,
                    nota: livro.totalAvaliacoes == 0 ? null : livro.mediaNotas,
                    aoTocar: () => _abrirLivro(livro.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CartaoResumo extends StatelessWidget {
  final String valor;
  final String rotulo;

  const _CartaoResumo({required this.valor, required this.rotulo});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              valor,
              style: const TextStyle(
                fontFamily: Fontes.serifa,
                fontSize: 32,
                height: 1.1,
                color: Cores.marinho,
              ),
            ),
            const SizedBox(height: 4),
            Text(rotulo, style: const TextStyle(fontSize: 12, color: Cores.textoSuave)),
          ],
        ),
      ),
    );
  }
}

/// Cartão azul-marinho com o livro que a pessoa está lendo agora.
class _CartaoContinueLendo extends StatelessWidget {
  final ItemEstante item;
  final VoidCallback aoAbrirLivro;
  final VoidCallback aoAbrirEstante;

  const _CartaoContinueLendo({
    required this.item,
    required this.aoAbrirLivro,
    required this.aoAbrirEstante,
  });

  @override
  Widget build(BuildContext context) {
    const claro = Color(0xCCFFFFFF);
    return Container(
      decoration: BoxDecoration(
        color: Cores.marinho,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.menu_book_outlined, size: 16, color: claro),
              SizedBox(width: 8),
              Text(
                'CONTINUE LENDO',
                style: TextStyle(
                  color: claro,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: aoAbrirLivro,
            child: Row(
              children: [
                CapaLivro(
                  url: item.capaUrl,
                  titulo: item.tituloLivro,
                  autor: item.autorLivro,
                  largura: 64,
                  altura: 96,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.tituloLivro,
                        style: const TextStyle(
                          fontFamily: Fontes.serifa,
                          fontSize: 24,
                          height: 1.15,
                          color: Colors.white,
                        ),
                      ),
                      if (item.autorLivro != null) ...[
                        const SizedBox(height: 4),
                        Text(item.autorLivro!, style: const TextStyle(color: claro, fontSize: 13)),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        item.dataInicio == null
                            ? 'Leitura em andamento'
                            : 'Lendo desde ${Datas.paraTela(item.dataInicio)}',
                        style: const TextStyle(color: claro, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0x33FFFFFF)),
          InkWell(
            onTap: aoAbrirEstante,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ver minha estante',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.north_east, size: 18, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartaoEstanteVazia extends StatelessWidget {
  final VoidCallback aoExplorar;

  const _CartaoEstanteVazia({required this.aoExplorar});

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Cores.fundoSecao,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sua estante está vazia', style: textos.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Procure um livro em Explorar e adicione à sua estante.',
            style: textos.bodyMedium?.copyWith(color: Cores.textoSuave),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: aoExplorar,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Explorar livros'),
          ),
        ],
      ),
    );
  }
}
