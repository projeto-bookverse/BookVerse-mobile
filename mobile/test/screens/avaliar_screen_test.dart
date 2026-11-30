import 'dart:convert';

import 'package:bookverse_mobile/models/avaliacao.dart';
import 'package:bookverse_mobile/models/usuario.dart';
import 'package:bookverse_mobile/screens/avaliar_screen.dart';
import 'package:bookverse_mobile/services/api_service.dart';
import 'package:bookverse_mobile/services/sessao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/respostas.dart';
import '../helpers/telas.dart';

void main() {
  late List<http.Request> requisicoes;

  setUp(() {
    requisicoes = [];
    Sessao.iniciar(
      'token-teste',
      const Usuario(id: 'u-1', nome: 'Leitora Teste', email: 'leitora@teste.com', tipoConta: 'LEITOR'),
    );
  });

  tearDown(Sessao.encerrar);

  void responderCom(http.Response resposta) {
    ApiService.cliente = MockClient((requisicao) async {
      requisicoes.add(requisicao);
      return resposta;
    });
  }

  Map<String, dynamic> avaliacaoJson(int nota) => {
    'id': 'a-1',
    'usuarioId': 'u-1',
    'nomeUsuario': 'Leitora Teste',
    'livroId': 'l-1',
    'nota': nota,
    'textoResenha': null,
    'flagSpoiler': false,
    'criadoEm': '2026-11-19T10:00:00',
  };

  Finder estrelasCheias() => find.byIcon(Icons.star);

  testWidgets('deve exigir a nota e não chamar a API quando nenhuma estrela foi escolhida', (tester) async {
    responderCom(respostaJson(avaliacaoJson(5), 201));
    await abrirTela(tester, const AvaliarScreen(livroId: 'l-1', tituloLivro: 'Vidas Secas'));

    await tester.ensureVisible(find.byKey(const Key('botao_salvar_avaliacao')));

    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_salvar_avaliacao')));
    await tester.pump();

    expect(find.text('Escolha uma nota de 1 a 5.'), findsOneWidget);
    expect(requisicoes, isEmpty);
  });

  testWidgets('deve marcar as estrelas até a escolhida e enviar essa nota à API', (tester) async {
    responderCom(respostaJson(avaliacaoJson(4), 201));
    final resultado = await abrirTela(
      tester,
      const AvaliarScreen(livroId: 'l-1', tituloLivro: 'Vidas Secas'),
    );

    await tester.tap(find.byKey(const Key('estrela_4')));
    await tester.pump();
    expect(estrelasCheias(), findsNWidgets(4));

    await tester.ensureVisible(find.byKey(const Key('botao_salvar_avaliacao')));

    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_salvar_avaliacao')));
    await tester.pumpAndSettle();

    expect(requisicoes.single.method, 'POST');
    expect(requisicoes.single.url.path, '/avaliacoes');
    expect(jsonDecode(requisicoes.single.body), {
      'livroId': 'l-1',
      'nota': 4,
      'textoResenha': null,
      'flagSpoiler': false,
    });
    expect(resultado.fechou, isTrue);
    expect(resultado.valor, true);
    expect(find.text('Avaliação publicada.'), findsOneWidget);
  });

  testWidgets('deve mostrar a mensagem da API e continuar na tela quando a avaliação é recusada', (tester) async {
    responderCom(respostaErro(409, 'Este usuário já avaliou este livro.'));
    final resultado = await abrirTela(
      tester,
      const AvaliarScreen(livroId: 'l-1', tituloLivro: 'Vidas Secas'),
    );

    await tester.tap(find.byKey(const Key('estrela_5')));
    await tester.ensureVisible(find.byKey(const Key('botao_salvar_avaliacao')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_salvar_avaliacao')));
    await tester.pumpAndSettle();

    expect(find.text('Este usuário já avaliou este livro.'), findsOneWidget);
    expect(resultado.fechou, isFalse);
  });

  testWidgets('deve abrir preenchido e usar PUT quando o leitor já avaliou o livro', (tester) async {
    responderCom(respostaJson(avaliacaoJson(2)));
    const existente = Avaliacao(
      id: 'a-1',
      usuarioId: 'u-1',
      nomeUsuario: 'Leitora Teste',
      livroId: 'l-1',
      nota: 3,
      textoResenha: 'Gostei.',
    );
    await abrirTela(
      tester,
      const AvaliarScreen(livroId: 'l-1', tituloLivro: 'Vidas Secas', avaliacaoExistente: existente),
    );

    expect(estrelasCheias(), findsNWidgets(3));
    expect(find.text('Gostei.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('estrela_2')));
    await tester.ensureVisible(find.byKey(const Key('botao_salvar_avaliacao')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('botao_salvar_avaliacao')));
    await tester.pumpAndSettle();

    expect(requisicoes.single.method, 'PUT');
    expect(requisicoes.single.url.path, '/avaliacoes/a-1');
    expect(jsonDecode(requisicoes.single.body)['nota'], 2);
  });
}
