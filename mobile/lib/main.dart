import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'screens/login_screen.dart';
import 'tema.dart';

void main() {
  runApp(const BookVerseApp());
}

/// App mobile do leitor do BookVerse: catálogo, estante pessoal e avaliações.
class BookVerseApp extends StatelessWidget {
  const BookVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookVerse',
      debugShowCheckedModeBanner: false,
      // Cores, fontes e estilo dos componentes, seguindo o protótipo do Figma (lib/tema.dart).
      theme: TemaBookVerse.criar(),
      // Textos do Material (calendário, botões padrão) em português do Brasil.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('pt', 'BR')],
      locale: const Locale('pt', 'BR'),
      // Faixa "SIMULADO" no canto da tela quando o app não está usando a API real.
      builder: (context, child) => Config.usarDadosSimulados
          ? Banner(
              message: 'SIMULADO',
              location: BannerLocation.bottomStart,
              child: child!,
            )
          : child!,
      home: const LoginScreen(),
    );
  }
}
