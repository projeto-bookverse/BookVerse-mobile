import 'package:bookverse_mobile/screens/cadastro_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';

void main() {
  late List<String> chamadas;

  setUp(() {
    chamadas = [];
    ApiService.cliente = MockClient((requisicao) async {
      chamadas.add(requisicao.url.path);
      return respostaJson({});
    });
  });

  Future<void> enviar(WidgetTester tester) async {
    final botao = find.byKey(const Key('botao_cadastrar'));
    await tester.ensureVisible(botao);
    await tester.pump();
    await tester.tap(botao);
    await tester.pump();
  }

  testWidgets('deve mostrar um erro em cada campo obrigatório vazio e não chamar a API', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

    await enviar(tester);

    expect(find.text('Informe seu nome.'), findsOneWidget);
    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Crie uma senha.'), findsOneWidget);
    expect(find.text('Repita a senha.'), findsOneWidget);
    expect(find.text('Informe a data de nascimento.'), findsOneWidget);
    expect(chamadas, isEmpty);
  });

  testWidgets('deve recusar senha curta e confirmação diferente', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

    await tester.enterText(find.byKey(const Key('campo_nome')), 'Nova Leitora');
    await tester.enterText(find.byKey(const Key('campo_email')), 'nova@teste.com');
    await tester.enterText(find.byKey(const Key('campo_senha')), '1234');
    await tester.enterText(find.byKey(const Key('campo_confirmacao')), '4321');
    await enviar(tester);

    expect(find.text('A senha deve ter pelo menos 8 caracteres.'), findsOneWidget);
    expect(find.text('As senhas não são iguais.'), findsOneWidget);
    expect(chamadas, isEmpty);
  });

  testWidgets('não deve oferecer escolha de tipo de conta (o app só cria leitores)', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

    expect(find.textContaining('ADMIN'), findsNothing);
    expect(find.textContaining('Administrador'), findsNothing);
    expect(find.textContaining('leitor'), findsOneWidget);
  });
}
