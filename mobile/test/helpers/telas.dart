import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Guarda o valor com que uma tela foi fechada (`Navigator.pop`).
class ResultadoDaTela {
  bool fechou = false;
  Object? valor;
}

/// Monta um app de teste com um botão que abre [tela] por cima, como a navegação
/// real do app faz, e devolve onde o resultado da tela vai ser guardado.
Future<ResultadoDaTela> abrirTela(WidgetTester tester, Widget tela) async {
  final resultado = ResultadoDaTela();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                resultado.valor = await Navigator.of(context).push<Object?>(
                  MaterialPageRoute<Object?>(builder: (_) => tela),
                );
                resultado.fechou = true;
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return resultado;
}
