import 'package:bookverse_mobile/screens/login_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';

void main() {
  late List<String> chamadas;

  setUp(() {
    chamadas = [];
    Sessao.encerrar();
  });

  tearDown(Sessao.encerrar);

  Future<void> abrirLogin(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
  }

  testWidgets('deve mostrar os erros e não chamar a API quando os campos estão vazios', (tester) async {
    ApiService.cliente = MockClient((requisicao) async {
      chamadas.add(requisicao.url.path);
      return respostaJson({});
    });
    await abrirLogin(tester);

    await tester.ensureVisible(find.byKey(const Key('botao_entrar')));

    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_entrar')));
    await tester.pump();

    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
    expect(chamadas, isEmpty);
  });

  testWidgets('deve recusar e-mail em formato inválido', (tester) async {
    await abrirLogin(tester);

    await tester.enterText(find.byKey(const Key('campo_email')), 'leitora');
    await tester.enterText(find.byKey(const Key('campo_senha')), '12345678');
    await tester.ensureVisible(find.byKey(const Key('botao_entrar')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_entrar')));
    await tester.pump();

    expect(find.text('Digite um e-mail válido.'), findsOneWidget);
  });

  testWidgets('deve mostrar a mensagem da API e continuar no login quando a senha está errada', (tester) async {
    ApiService.cliente = MockClient(
      (_) async => respostaErro(401, 'E-mail ou senha inválidos.'),
    );
    await abrirLogin(tester);

    await tester.enterText(find.byKey(const Key('campo_email')), 'leitora@teste.com');
    await tester.enterText(find.byKey(const Key('campo_senha')), 'errada123');
    await tester.ensureVisible(find.byKey(const Key('botao_entrar')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_entrar')));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha inválidos.'), findsOneWidget);
    expect(find.byKey(const Key('botao_entrar')), findsOneWidget);
    expect(Sessao.ativa, isFalse);
  });

  testWidgets('deve entrar e abrir o início com o resumo quando a API aceita o login', (tester) async {
    ApiService.cliente = MockClient((requisicao) async {
      chamadas.add('${requisicao.method} ${requisicao.url.path}');
      if (requisicao.url.path == '/autenticacao/login') {
        return respostaJson({
          'token': 'token-teste',
          'tipo': 'Bearer',
          'expiraEm': '2026-11-19T22:30:00-03:00',
          'usuario': {
            'id': 'u-1',
            'nome': 'Leitora Teste',
            'email': 'leitora@teste.com',
            'tipoConta': 'LEITOR',
          },
        });
      }
      if (requisicao.url.path == '/livros') return respostaJson(paginaJson([]));
      return respostaJson([]);
    });
    await abrirLogin(tester);

    await tester.enterText(find.byKey(const Key('campo_email')), 'leitora@teste.com');
    await tester.enterText(find.byKey(const Key('campo_senha')), '12345678');
    await tester.ensureVisible(find.byKey(const Key('botao_entrar')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_entrar')));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Leitora'), findsOneWidget);
    expect(find.text('Sua estante está vazia'), findsOneWidget);
    // Depois do login, a tela principal abre com a barra inferior.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(chamadas, [
      'POST /autenticacao/login',
      'GET /usuarios/u-1/estante',
      'GET /usuarios/u-1/avaliacoes',
      'GET /livros',
    ]);
  });
}
