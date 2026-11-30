import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/screens/estante_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';

void main() {
  setUp(() {
    Sessao.iniciar(
      'token-vencido',
      const Usuario(id: 'u-1', nome: 'Leitora Teste', email: 'leitora@teste.com', tipoConta: 'LEITOR'),
    );
  });

  tearDown(Sessao.encerrar);

  Map<String, dynamic> item(String id, String titulo, String status) => {
    'id': id,
    'usuarioId': 'u-1',
    'livroId': 'livro-$id',
    'tituloLivro': titulo,
    'status': status,
    'dataInicio': null,
    'dataFim': null,
  };

  testWidgets('deve filtrar a estante pelo status escolhido', (tester) async {
    ApiService.cliente = MockClient((requisicao) async {
      if (requisicao.url.path == '/livros') return respostaJson(paginaJson([]));
      return respostaJson([
        item('1', 'Vidas Secas', 'LENDO'),
        item('2', 'Dom Casmurro', 'LIDO'),
      ]);
    });
    await tester.pumpWidget(const MaterialApp(home: EstanteScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Vidas Secas'), findsOneWidget);
    expect(find.text('Dom Casmurro'), findsOneWidget);

    await tester.tap(find.text('Lido (1)'));
    await tester.pump();

    expect(find.text('Dom Casmurro'), findsOneWidget);
    expect(find.text('Vidas Secas'), findsNothing);

    // Os filtros ficam numa faixa com rolagem horizontal.
    await tester.ensureVisible(find.text('Abandonado (0)'));
    await tester.tap(find.text('Abandonado (0)'));
    await tester.pump();

    expect(find.text('Nenhum livro com o status "Abandonado".'), findsOneWidget);
  });

  testWidgets('deve voltar ao login quando a API responde 401 (token vencido)', (tester) async {
    ApiService.cliente = MockClient(
      (_) async => respostaErro(401, 'É necessário entrar no sistema para acessar este recurso.'),
    );
    await tester.pumpWidget(const MaterialApp(home: EstanteScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('botao_entrar')), findsOneWidget);
    expect(find.text('Sua sessão expirou. Entre novamente.'), findsOneWidget);
    expect(Sessao.ativa, isFalse);
  });
}
