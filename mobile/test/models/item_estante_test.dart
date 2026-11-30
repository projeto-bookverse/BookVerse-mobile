import 'package:bookverse_mobile/models/item_estante.dart';
import 'package:bookverse_mobile/models/livro.dart';
import 'package:flutter_test/flutter_test.dart';

/// A API ainda não manda a capa na estante; o app completa com os dados do catálogo.
void main() {
  const catalogo = [
    Livro(
      id: 'l-1',
      titulo: 'O Hobbit',
      autor: 'J.R.R. Tolkien',
      genero: 'Fantasia',
      capaUrl: 'https://capas.exemplo/hobbit.jpg',
    ),
  ];

  ItemEstante item(String livroId, {String? capaUrl}) => ItemEstante(
    id: 'item-$livroId',
    usuarioId: 'u-1',
    livroId: livroId,
    tituloLivro: 'Título',
    status: StatusLeitura.lendo,
    capaUrl: capaUrl,
  );

  test('deve preencher capa e autor com o livro de mesmo ID do catálogo', () {
    final completos = completarComCatalogo([item('l-1')], catalogo);

    expect(completos.single.capaUrl, 'https://capas.exemplo/hobbit.jpg');
    expect(completos.single.autorLivro, 'J.R.R. Tolkien');
  });

  test('deve manter a capa que a API já mandou e deixar sem capa o livro fora do catálogo', () {
    final completos = completarComCatalogo([
      item('l-1', capaUrl: 'https://api/capa-propria.jpg'),
      item('l-9'),
    ], catalogo);

    expect(completos[0].capaUrl, 'https://api/capa-propria.jpg');
    expect(completos[1].capaUrl, isNull);
    expect(completos[1].autorLivro, isNull);
  });

  test('deve ler capa e autor do JSON quando a API passar a enviá-los', () {
    final lido = ItemEstante.fromJson({
      'id': 'item-1',
      'usuarioId': 'u-1',
      'livroId': 'l-1',
      'tituloLivro': 'O Hobbit',
      'status': 'LIDO',
      'dataInicio': null,
      'dataFim': null,
      'capaUrl': 'https://api/hobbit.jpg',
      'autorLivro': 'J.R.R. Tolkien',
    });

    expect(lido.capaUrl, 'https://api/hobbit.jpg');
    expect(lido.autorLivro, 'J.R.R. Tolkien');
  });
}
