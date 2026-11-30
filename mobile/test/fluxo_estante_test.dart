import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/screens/detalhe_livro_screen.dart';
import 'package:bookverse_mobile/screens/estante_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/api_falsa.dart';
import 'helpers/respostas.dart';

/// Ensaio automático da demonstração pedida na proposta da faculdade:
/// Cadastrar → Consultar → Alterar → Consultar novamente → Excluir,
/// passando pelas telas de verdade e por uma API falsa que segue o contrato.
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

  Future<void> escolherStatus(WidgetTester tester, String rotulo) async {
    await tester.tap(find.byKey(const Key('campo_status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(rotulo).last);
    await tester.pumpAndSettle();
  }

  testWidgets('deve adicionar, consultar, alterar, consultar de novo e remover um livro da estante', (tester) async {
    // 1. Adicionar (Create): detalhe do livro → "Adicionar à estante" → status → salvar.
    await tester.pumpWidget(const MaterialApp(home: DetalheLivroScreen(livroId: 'l-1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('botao_adicionar_estante')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_adicionar_estante')));
    await tester.pumpAndSettle();
    await escolherStatus(tester, 'Quero ler');
    await tester.tap(find.byKey(const Key('botao_salvar_estante')));
    await tester.pumpAndSettle();

    expect(find.text('"Vidas Secas" foi adicionado à sua estante.'), findsOneWidget);
    expect(api.estante.single['status'], 'QUERO_LER');

    // Agora que o livro está na estante, o detalhe não oferece adicionar de novo:
    // mostra o status e as opções de alterar ou remover.
    expect(find.byKey(const Key('botao_adicionar_estante')), findsNothing);
    expect(find.byKey(const Key('botao_remover_estante')), findsOneWidget);
    expect(find.text('Quero ler'), findsOneWidget);

    // 2. Consultar (Read): a estante mostra o livro com o status escolhido.
    // A chave nova faz o Flutter montar um app do zero, sem as telas anteriores.
    await tester.pumpWidget(const MaterialApp(key: Key('app_estante'), home: EstanteScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Vidas Secas'), findsOneWidget);
    expect(find.text('Quero ler'), findsOneWidget);
    expect(find.text('Sem datas'), findsOneWidget);
    final consultasAntes = api.quantasVezes('GET /usuarios/u-1/estante');

    // 3. Alterar (Update): lápis → novo status → salvar.
    await tester.tap(find.byKey(const Key('alterar_item-1')));
    await tester.pumpAndSettle();
    await escolherStatus(tester, 'Lido');
    await tester.tap(find.byKey(const Key('botao_salvar_estante')));
    await tester.pumpAndSettle();

    // 4. Consultar novamente: a lista foi buscada de novo na API e mostra o novo status.
    expect(api.chamadas, contains('PUT /estantes/item-1'));
    expect(api.quantasVezes('GET /usuarios/u-1/estante'), consultasAntes + 1);
    expect(find.text('Lido'), findsOneWidget);
    expect(api.estante.single['status'], 'LIDO');

    // 5. Remover (Delete): lixeira → confirmar → a lista volta vazia.
    await tester.tap(find.byKey(const Key('remover_item-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar_remocao')));
    await tester.pumpAndSettle();

    expect(api.chamadas, contains('DELETE /estantes/item-1'));
    expect(api.estante, isEmpty);
    expect(find.text('Sua estante está vazia.\nAdicione livros a partir do catálogo.'), findsOneWidget);
  });
}
