import '../utils/datas.dart';
import 'livro.dart';

/// Status de leitura de um livro na estante.
///
/// A API envia e recebe o valor em maiúsculas (`QUERO_LER`, `LENDO`, `LIDO`,
/// `ABANDONADO`); a tela mostra o rótulo em português.
enum StatusLeitura {
  queroLer('QUERO_LER', 'Quero ler'),
  lendo('LENDO', 'Lendo'),
  lido('LIDO', 'Lido'),
  abandonado('ABANDONADO', 'Abandonado');

  const StatusLeitura(this.valorApi, this.rotulo);

  /// Como o status aparece no JSON da API.
  final String valorApi;

  /// Como o status aparece na tela.
  final String rotulo;

  static StatusLeitura daApi(String valor) {
    for (final status in StatusLeitura.values) {
      if (status.valorApi == valor) return status;
    }
    throw FormatException('Status de leitura desconhecido: $valor');
  }
}

/// Item da estante do usuário, no formato de `GET /usuarios/{id}/estante`.
class ItemEstante {
  final String id;
  final String usuarioId;
  final String livroId;

  /// A API já manda o título do livro, para a estante não precisar buscar livro por livro.
  final String tituloLivro;
  final StatusLeitura status;
  final DateTime? dataInicio;
  final DateTime? dataFim;

  /// Capa e autor do livro. A API ainda não manda esses campos na estante,
  /// então o app completa com os dados do catálogo ([comDadosDoLivro]).
  final String? capaUrl;
  final String? autorLivro;

  const ItemEstante({
    required this.id,
    required this.usuarioId,
    required this.livroId,
    required this.tituloLivro,
    required this.status,
    this.dataInicio,
    this.dataFim,
    this.capaUrl,
    this.autorLivro,
  });

  factory ItemEstante.fromJson(Map<String, dynamic> json) {
    return ItemEstante(
      id: json['id'] as String,
      usuarioId: json['usuarioId'] as String,
      livroId: json['livroId'] as String,
      tituloLivro: (json['tituloLivro'] ?? '') as String,
      status: StatusLeitura.daApi(json['status'] as String),
      dataInicio: Datas.daApi(json['dataInicio']),
      dataFim: Datas.daApi(json['dataFim']),
      // Lidos só se um dia a API passar a enviá-los (pedido ao time de backend).
      capaUrl: json['capaUrl'] as String?,
      autorLivro: json['autorLivro'] as String?,
    );
  }

  /// Cópia do item com a capa e o autor do [livro] correspondente do catálogo.
  ItemEstante comDadosDoLivro(Livro? livro) {
    if (livro == null) return this;
    return ItemEstante(
      id: id,
      usuarioId: usuarioId,
      livroId: livroId,
      tituloLivro: tituloLivro,
      status: status,
      dataInicio: dataInicio,
      dataFim: dataFim,
      capaUrl: capaUrl ?? livro.capaUrl,
      autorLivro: autorLivro ?? livro.autor,
    );
  }
}

/// Junta cada item da estante com o livro do catálogo que tem o mesmo ID.
List<ItemEstante> completarComCatalogo(List<ItemEstante> itens, List<Livro> catalogo) {
  final livrosPorId = {for (final livro in catalogo) livro.id: livro};
  return itens.map((item) => item.comDadosDoLivro(livrosPorId[item.livroId])).toList();
}
