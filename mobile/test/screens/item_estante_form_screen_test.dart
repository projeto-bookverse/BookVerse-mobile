import 'package:bookverse_mobile/models/item_estante.dart';
import 'package:bookverse_mobile/screens/item_estante_form_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';
import '../helpers/telas.dart';

void main() {
  late List<String> chamadas;

  setUp(() {
    chamadas = [];
    ApiService.cliente = MockClient((requisicao) async {
      chamadas.add('${requisicao.method} ${requisicao.url.path}');
      return respostaJson({});
    });
  });

  testWidgets('deve exigir o status de leitura antes de adicionar', (tester) async {
    await abrirTela(
      tester,
      const ItemEstanteFormScreen.adicionar(livroId: 'l-1', tituloLivro: 'Vidas Secas'),
    );

    await tester.tap(find.byKey(const Key('botao_salvar_estante')));
    await tester.pump();

    expect(find.text('Escolha o status de leitura.'), findsOneWidget);
    expect(chamadas, isEmpty);
  });

  testWidgets('deve recusar data de fim anterior à de início sem chamar a API', (tester) async {
    await abrirTela(
      tester,
      ItemEstanteFormScreen.alterar(
        item: ItemEstante(
          id: 'item-1',
          usuarioId: 'u-1',
          livroId: 'l-1',
          tituloLivro: 'Vidas Secas',
          status: StatusLeitura.lido,
          dataInicio: DateTime(2026, 11, 10),
          dataFim: DateTime(2026, 11, 1),
        ),
      ),
    );

    expect(find.text('10/11/2026'), findsOneWidget);
    expect(find.text('01/11/2026'), findsOneWidget);

    await tester.tap(find.byKey(const Key('botao_salvar_estante')));
    await tester.pump();

    expect(
      find.text('A data de fim não pode ser anterior à data de início.'),
      findsOneWidget,
    );
    expect(chamadas, isEmpty);
  });
}
