import 'package:material_ui/material_ui.dart';

import '../models/avaliacao.dart';
import '../services/api_service.dart';
import '../utils/validadores.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/mensagens.dart';
import '../widgets/seletor_estrelas.dart';

/// Avaliar um livro: nota de 1 a 5 (obrigatória), resenha opcional e marcação de spoiler.
///
/// - Sem avaliação anterior: `POST /avaliacoes`.
/// - Com avaliação anterior: abre preenchido e usa `PUT /avaliacoes/{id}`;
///   também permite excluir (`DELETE /avaliacoes/{id}`).
///
/// Fecha devolvendo `true` quando algo mudou.
class AvaliarScreen extends StatefulWidget {
  final String livroId;
  final String tituloLivro;
  final String? capaUrl;
  final Avaliacao? avaliacaoExistente;

  const AvaliarScreen({
    super.key,
    required this.livroId,
    required this.tituloLivro,
    this.capaUrl,
    this.avaliacaoExistente,
  });

  @override
  State<AvaliarScreen> createState() => _AvaliarScreenState();
}

class _AvaliarScreenState extends State<AvaliarScreen> {
  final _formulario = GlobalKey<FormState>();
  late final TextEditingController _resenha;
  int? _nota;
  bool _spoiler = false;
  bool _salvando = false;

  bool get _editando => widget.avaliacaoExistente != null;

  @override
  void initState() {
    super.initState();
    final existente = widget.avaliacaoExistente;
    _nota = existente?.nota;
    _spoiler = existente?.flagSpoiler ?? false;
    _resenha = TextEditingController(text: existente?.textoResenha ?? '');
  }

  @override
  void dispose() {
    _resenha.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _salvando = true);
    final texto = _resenha.text.trim();
    final resenha = texto.isEmpty ? null : texto;
    try {
      if (_editando) {
        await ApiService.atualizarAvaliacao(
          widget.avaliacaoExistente!.id,
          nota: _nota!,
          textoResenha: resenha,
          flagSpoiler: _spoiler,
        );
      } else {
        await ApiService.criarAvaliacao(
          livroId: widget.livroId,
          nota: _nota!,
          textoResenha: resenha,
          flagSpoiler: _spoiler,
        );
      }
      if (!mounted) return;
      mostrarSucesso(context, _editando ? 'Avaliação atualizada.' : 'Avaliação publicada.');
      Navigator.of(context).pop(true);
    } catch (erro) {
      if (!mounted) return;
      mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Excluir avaliação?'),
        content: const Text('Sua nota e sua resenha deste livro serão apagadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    setState(() => _salvando = true);
    try {
      await ApiService.excluirAvaliacao(widget.avaliacaoExistente!.id);
      if (!mounted) return;
      mostrarSucesso(context, 'Avaliação excluída.');
      Navigator.of(context).pop(true);
    } catch (erro) {
      if (!mounted) return;
      mostrarErro(context, erro);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar avaliação' : 'Avaliar livro')),
      body: SafeArea(
        child: Form(
          key: _formulario,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Row(
                children: [
                  CapaLivro(
                    url: widget.capaUrl,
                    titulo: widget.tituloLivro,
                    largura: 52,
                    altura: 78,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Etiqueta('Sua avaliação'),
                        const SizedBox(height: 8),
                        Text(widget.tituloLivro, style: tema.textTheme.headlineSmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text('Que nota você dá?', style: tema.textTheme.titleMedium),
              FormField<int>(
                key: const Key('campo_nota'),
                initialValue: _nota,
                validator: Validadores.nota,
                builder: (campo) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SeletorEstrelas(
                      nota: campo.value,
                      aoEscolher: (nota) {
                        campo.didChange(nota);
                        setState(() => _nota = nota);
                      },
                    ),
                    if (campo.hasError)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          campo.errorText!,
                          style: TextStyle(color: tema.colorScheme.error, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('campo_resenha'),
                controller: _resenha,
                maxLines: 6,
                maxLength: Validadores.tamanhoMaximoResenha,
                decoration: const InputDecoration(
                  labelText: 'Resenha (opcional)',
                  hintText: 'O que ficou com você depois da última página?',
                  alignLabelWithHint: true,
                ),
              ),
              SwitchListTile(
                key: const Key('campo_spoiler'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Minha resenha contém spoiler'),
                subtitle: const Text('Os outros leitores verão um aviso antes do texto.'),
                value: _spoiler,
                onChanged: (valor) => setState(() => _spoiler = valor),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('botao_salvar_avaliacao'),
                onPressed: _salvando ? null : _salvar,
                child: _salvando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_editando ? 'Salvar alterações' : 'Publicar avaliação'),
              ),
              if (_editando) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _salvando ? null : _excluir,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir minha avaliação'),
                  style: TextButton.styleFrom(foregroundColor: tema.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
