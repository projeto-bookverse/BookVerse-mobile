import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/screens/principal_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';

/// Tela principal: barra inferior com Início, Explorar e Estante, e as vitrines do Início.
void main() {
  setUp(() {
    Sessao.iniciar(
      'token-teste',
      const Usuario(id: 'u-1', nome: 'Leitora Teste', email: 'leitora@teste.com', tipoConta: 'LEITOR'),
    );
    ApiService.cliente = MockClient((requisicao) async {
      switch (requisicao.url.path) {
        case '/livros':
          return respostaJson(
            paginaJson([
              livroJson(id: 'l-1', titulo: 'Torto Arado', mediaNotas: 4.8, totalAvaliacoes: 5),
              livroJson(id: 'l-2', titulo: 'O Hobbit', autor: 'J.R.R. Tolkien'),
              livroJson(id: 'l-3', titulo: 'Duna', mediaNotas: 4.1, totalAvaliacoes: 2),
            ]),
          );
        case '/usuarios/u-1/estante':
          return respostaJson([
            {
              'id': 'item-1',
              'usuarioId': 'u-1',
              'livroId': 'l-2',
              'tituloLivro': 'O Hobbit',
              'status': 'LENDO',
              'dataInicio': '2026-11-01',
              'dataFim': null,
            },
          ]);
        default:
          return respostaJson([]);
      }
    });
  });

  tearDown(Sessao.encerrar);

  testWidgets('deve abrir no Início com o livro em leitura e as vitrines', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrincipalScreen()));
    await tester.pumpAndSettle();

    expect(find.text('CONTINUE LENDO'), findsOneWidget);
    // O autor vem do catálogo, porque a estante da API não traz esse dado.
    expect(find.text('J.R.R. Tolkien'), findsWidgets);

    // As vitrines ficam mais abaixo: rola até elas.
    final rolagem = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Na sua estante'), 200, scrollable: rolagem);
    expect(find.text('Na sua estante'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Mais bem avaliados'), 200, scrollable: rolagem);
    await tester.scrollUntilVisible(find.text('Duna').last, 200, scrollable: rolagem);
    // Só livros avaliados entram na vitrine, do maior para o menor média.
    final torto = tester.getTopLeft(find.text('Torto Arado').last);
    final duna = tester.getTopLeft(find.text('Duna').last);
    expect(torto.dx, lessThan(duna.dx));
  });

  testWidgets('deve trocar de tela pelas abas da barra inferior', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrincipalScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Estante'));
    await tester.pumpAndSettle();
    expect(find.text('SUA BIBLIOTECA PESSOAL'), findsOneWidget);
    expect(find.text('Lendo (1)'), findsOneWidget);

    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campo_busca')), findsOneWidget);

    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Leitora'), findsOneWidget);
  });

  testWidgets('o botão "Adicionar livro" da estante deve levar para Explorar, e a seta voltar para a estante', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrincipalScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estante'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('botao_adicionar_livro')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('campo_busca')), findsOneWidget);
    // Continua na tela principal (troca de aba, não abre tela por cima).
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('SUA BIBLIOTECA PESSOAL'), findsOneWidget);
  });

  testWidgets('a seta de Explorar e o "voltar" do Android devem levar de volta ao Início', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrincipalScreen()));
    await tester.pumpAndSettle();

    // No Início não há seta: é a primeira tela depois do login.
    expect(find.byTooltip('Back'), findsNothing);

    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Leitora'), findsOneWidget);

    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    // Simula o botão "voltar" do sistema Android.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Olá, Leitora'), findsOneWidget);
  });
}
