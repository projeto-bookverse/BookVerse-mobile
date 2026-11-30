import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/screens/catalogo_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';

void main() {
  setUp(() {
    Sessao.iniciar(
      'token-teste',
      const Usuario(id: 'u-1', nome: 'Leitora Teste', email: 'leitora@teste.com', tipoConta: 'LEITOR'),
    );
  });

  tearDown(Sessao.encerrar);

  final catalogo = paginaJson([
    livroJson(id: 'l-1', titulo: '1984', autor: 'George Orwell', genero: 'Ficção Científica'),
    livroJson(id: 'l-2', titulo: 'Grande Sertão: Veredas', autor: 'João Guimarães Rosa'),
  ]);

  testWidgets('deve mostrar carregando e depois a lista de livros', (tester) async {
    ApiService.cliente = MockClient((_) async => respostaJson(catalogo));
    await tester.pumpWidget(const MaterialApp(home: CatalogoScreen()));

    expect(find.text('Carregando o catálogo...'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('livro_l-1')), findsOneWidget);
    expect(find.byKey(const Key('livro_l-2')), findsOneWidget);
  });

  testWidgets('deve filtrar sem diferenciar acentos e avisar quando nada combina', (tester) async {
    ApiService.cliente = MockClient((_) async => respostaJson(catalogo));
    await tester.pumpWidget(const MaterialApp(home: CatalogoScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('campo_busca')), 'sertao');
    await tester.pump();
    expect(find.byKey(const Key('livro_l-2')), findsOneWidget);
    expect(find.byKey(const Key('livro_l-1')), findsNothing);

    await tester.enterText(find.byKey(const Key('campo_busca')), 'orwell');
    await tester.pump();
    expect(find.byKey(const Key('livro_l-1')), findsOneWidget);

    // O termo digitado também é normalizado: acento e maiúsculas não importam.
    await tester.enterText(find.byKey(const Key('campo_busca')), 'FICÇÃO');
    await tester.pump();
    expect(find.byKey(const Key('livro_l-1')), findsOneWidget);
    expect(find.byKey(const Key('livro_l-2')), findsNothing);

    await tester.enterText(find.byKey(const Key('campo_busca')), 'xyz');
    await tester.pump();
    expect(find.text('Nenhum livro encontrado para "xyz".'), findsOneWidget);
  });

  testWidgets('deve mostrar o estado vazio quando o catálogo não tem livros', (tester) async {
    ApiService.cliente = MockClient((_) async => respostaJson(paginaJson([], totalPaginas: 0)));
    await tester.pumpWidget(const MaterialApp(home: CatalogoScreen()));
    await tester.pumpAndSettle();

    expect(find.text('O catálogo ainda não tem livros.'), findsOneWidget);
  });

  testWidgets('deve mostrar o erro e carregar ao tocar em "Tentar de novo"', (tester) async {
    var apiNoAr = false;
    ApiService.cliente = MockClient((_) async {
      if (!apiNoAr) throw http.ClientException('Connection refused');
      return respostaJson(catalogo);
    });
    await tester.pumpWidget(const MaterialApp(home: CatalogoScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Não foi possível conectar à API'), findsOneWidget);

    apiNoAr = true;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('livro_l-1')), findsOneWidget);
  });
}
