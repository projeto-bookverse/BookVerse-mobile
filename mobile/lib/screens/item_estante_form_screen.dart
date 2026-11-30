import 'package:material_ui/material_ui.dart';

import '../models/item_estante.dart';
import '../services/api_service.dart';
import '../utils/datas.dart';
import '../utils/validadores.dart';
import '../widgets/cabecalho_secao.dart';
import '../widgets/capa_livro.dart';
import '../widgets/mensagens.dart';

/// Formulário de um item da estante: status de leitura e datas.
///
/// - `ItemEstanteFormScreen.adicionar`: inclui o livro (`POST /estantes`).
/// - `ItemEstanteFormScreen.alterar`: altera um item existente (`PUT /estantes/{id}`).
///
/// Fecha devolvendo `true` quando salvou.
class ItemEstanteFormScreen extends StatefulWidget {
  final String livroId;
  final String tituloLivro;
  final String? capaUrl;

  /// Item sendo alterado; null quando é uma inclusão.
  final ItemEstante? item;

  const ItemEstanteFormScreen.adicionar({
    super.key,
    required this.livroId,
    required this.tituloLivro,
    this.capaUrl,
  }) : item = null;

  ItemEstanteFormScreen.alterar({super.key, required ItemEstante this.item})
    : livroId = item.livroId,
      tituloLivro = item.tituloLivro,
      capaUrl = item.capaUrl;

  @override
  State<ItemEstanteFormScreen> createState() => _ItemEstanteFormScreenState();
}

class _ItemEstanteFormScreenState extends State<ItemEstanteFormScreen> {
  final _formulario = GlobalKey<FormState>();
  final _inicioTexto = TextEditingController();
  final _fimTexto = TextEditingController();
  StatusLeitura? _status;
  DateTime? _dataInicio;
  DateTime? _dataFim;
  bool _salvando = false;

  bool get _alterando => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _status = item.status;
      _dataInicio = item.dataInicio;
      _dataFim = item.dataFim;
    }
    _inicioTexto.text = _dataInicio == null ? '' : Datas.paraTela(_dataInicio);
    _fimTexto.text = _dataFim == null ? '' : Datas.paraTela(_dataFim);
  }

  @override
  void dispose() {
    _inicioTexto.dispose();
    _fimTexto.dispose();
    super.dispose();
  }

  Future<void> _escolherData({required bool inicio}) async {
    final hoje = Datas.hoje();
    final atual = inicio ? _dataInicio : _dataFim;
    final escolhida = await showDatePicker(
      context: context,
      initialDate: atual != null && !atual.isAfter(hoje) ? atual : hoje,
      firstDate: DateTime(1900),
      lastDate: hoje,
      helpText: inicio ? 'Data de início da leitura' : 'Data de fim da leitura',
    );
    if (escolhida == null) return;
    setState(() {
      if (inicio) {
        _dataInicio = escolhida;
        _inicioTexto.text = Datas.paraTela(escolhida);
      } else {
        _dataFim = escolhida;
        _fimTexto.text = Datas.paraTela(escolhida);
      }
    });
  }

  void _limparData({required bool inicio}) {
    setState(() {
      if (inicio) {
        _dataInicio = null;
        _inicioTexto.clear();
      } else {
        _dataFim = null;
        _fimTexto.clear();
      }
    });
  }

  Future<void> _salvar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      if (_alterando) {
        await ApiService.atualizarItemDaEstante(
          widget.item!.id,
          status: _status!,
          dataInicio: _dataInicio,
          dataFim: _dataFim,
        );
      } else {
        await ApiService.adicionarNaEstante(
          livroId: widget.livroId,
          status: _status!,
          dataInicio: _dataInicio,
          dataFim: _dataFim,
        );
      }
      if (!mounted) return;
      mostrarSucesso(
        context,
        _alterando
            ? 'Estante atualizada.'
            : '"${widget.tituloLivro}" foi adicionado à sua estante.',
      );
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
    return Scaffold(
      appBar: AppBar(title: Text(_alterando ? 'Alterar leitura' : 'Adicionar à estante')),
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
                        Etiqueta(_alterando ? 'Sua leitura' : 'Nova leitura'),
                        const SizedBox(height: 8),
                        Text(
                          widget.tituloLivro,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              DropdownButtonFormField<StatusLeitura>(
                key: const Key('campo_status'),
                initialValue: _status,
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(8),
                decoration: const InputDecoration(
                  labelText: 'Status de leitura',
                  prefixIcon: Icon(Icons.bookmark_border),
                ),
                items: [
                  for (final status in StatusLeitura.values)
                    DropdownMenuItem(value: status, child: Text(status.rotulo)),
                ],
                onChanged: (status) => setState(() => _status = status),
                validator: Validadores.statusLeitura,
              ),
              const SizedBox(height: 16),
              _campoData(
                chave: 'campo_data_inicio',
                rotulo: 'Data de início (opcional)',
                controlador: _inicioTexto,
                inicio: true,
              ),
              const SizedBox(height: 16),
              _campoData(
                chave: 'campo_data_fim',
                rotulo: 'Data de fim (opcional)',
                controlador: _fimTexto,
                inicio: false,
                validador: (_) => Validadores.datasLeitura(_dataInicio, _dataFim),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('botao_salvar_estante'),
                onPressed: _salvando ? null : _salvar,
                child: _salvando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_alterando ? 'Salvar alterações' : 'Adicionar à estante'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campoData({
    required String chave,
    required String rotulo,
    required TextEditingController controlador,
    required bool inicio,
    FormFieldValidator<String>? validador,
  }) {
    return TextFormField(
      key: Key(chave),
      controller: controlador,
      readOnly: true,
      onTap: () => _escolherData(inicio: inicio),
      validator: validador,
      decoration: InputDecoration(
        labelText: rotulo,
        prefixIcon: const Icon(Icons.calendar_today_outlined),
        suffixIcon: controlador.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpar data',
                icon: const Icon(Icons.clear),
                onPressed: () => _limparData(inicio: inicio),
              ),
      ),
    );
  }
}
