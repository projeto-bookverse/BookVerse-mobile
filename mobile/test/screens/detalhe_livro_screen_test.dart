import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/screens/detalhe_livro_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/api_falsa.dart';
import '../helpers/respostas.dart';

/// Detalhe do livro: o botão muda conforme o livro já esteja ou não na estante.
void main() {
  late ApiFalsa api;

  setUp(() {
    Sessao.iniciar(
      'token-teste',
      const Usuario(id: 'u-1', nome: 'Leitora Teste', email: 'leitora@teste.com', tipoConta: 'LEITOR'),
    );
    api = ApiFalsa(
      token: 'token-teste',
      usuarioId: 'u-1',
      livros: [livroJson(id: 'l-1', titulo: 'Vidas Secas', autor: 'Graciliano Ramos')],
    );
    ApiService.cliente = api.cliente;
  });

  tearDown(Sessao.encerrar);

  Future<void> abrirDetalhe(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DetalheLivroScreen(livroId: 'l-1')));
    await tester.pumpAndSettle();
  }

  testWidgets('deve oferecer "Adicionar à estante" quando o livro não está na estante', (tester) async {
    await abrirDetalhe(tester);

    expect(find.byKey(const Key('botao_adicionar_estante')), findsOneWidget);
    expect(find.byKey(const Key('botao_remover_estante')), findsNothing);
  });

  testWidgets('deve mostrar status, alterar e remover quando o livro já está na estante', (tester) async {
    api.estante.add({
      'id': 'item-7',
      'usuarioId': 'u-1',
      'livroId': 'l-1',
      'tituloLivro': 'Vidas Secas',
      'status': 'LENDO',
      'dataInicio': '2026-11-01',
      'dataFim': null,
    });
    await abrirDetalhe(tester);

    expect(find.byKey(const Key('botao_adicionar_estante')), findsNothing);
    expect(find.text('Na sua estante'), findsOneWidget);
    expect(find.text('Lendo'), findsOneWidget);
    expect(find.text('Início: 01/11/2026 · Fim: —'), findsOneWidget);
    expect(find.byKey(const Key('botao_alterar_estante')), findsOneWidget);
  });

  testWidgets('remover pelo detalhe deve apagar na API e voltar a oferecer "Adicionar"', (tester) async {
    api.estante.add({
      'id': 'item-7',
      'usuarioId': 'u-1',
      'livroId': 'l-1',
      'tituloLivro': 'Vidas Secas',
      'status': 'LIDO',
      'dataInicio': null,
      'dataFim': null,
    });
    await abrirDetalhe(tester);

    await tester.ensureVisible(find.byKey(const Key('botao_remover_estante')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_remover_estante')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar_remocao')));
    await tester.pumpAndSettle();

    expect(api.chamadas, contains('DELETE /estantes/item-7'));
    expect(api.estante, isEmpty);
    expect(find.text('"Vidas Secas" foi removido da estante.'), findsOneWidget);
    expect(find.byKey(const Key('botao_adicionar_estante')), findsOneWidget);
  });
}
