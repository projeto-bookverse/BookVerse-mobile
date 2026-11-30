import 'package:material_ui/material_ui.dart';

/// Cores do BookVerse, tiradas do protótipo no Figma:
/// fundo creme, azul-marinho como cor principal e bordas suaves.
class Cores {
  static const Color fundo = Color(0xFFF7F5F0);
  static const Color fundoSecao = Color(0xFFEFECE5);
  static const Color superficie = Color(0xFFFFFFFF);
  static const Color campo = Color(0xFFECE9E2);
  static const Color borda = Color(0xFFE3DED4);
  static const Color marinho = Color(0xFF1B2D4A);
  static const Color texto = Color(0xFF1E2A3D);
  static const Color textoSuave = Color(0xFF6F737A);
  static const Color erro = Color(0xFFB3261E);
}

/// Fonte serifada dos títulos (arquivo em assets/fonts, declarado no pubspec.yaml).
/// O restante do texto usa a fonte padrão do Material (Roboto).
class Fontes {
  static const String serifa = 'SourceSerif4';
}

/// Tema visual do app: aplicado uma vez no MaterialApp e herdado por todas as telas.
class TemaBookVerse {
  static ThemeData criar() {
    final cores = ColorScheme.fromSeed(seedColor: Cores.marinho).copyWith(
      primary: Cores.marinho,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDCE3EE),
      onPrimaryContainer: Cores.marinho,
      secondary: Cores.marinho,
      onSecondary: Colors.white,
      secondaryContainer: Cores.campo,
      onSecondaryContainer: Cores.texto,
      surface: Cores.fundo,
      onSurface: Cores.texto,
      onSurfaceVariant: Cores.textoSuave,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: Cores.fundoSecao,
      surfaceContainerHigh: Cores.campo,
      surfaceContainerHighest: Cores.campo,
      outline: Cores.borda,
      outlineVariant: Cores.borda,
      error: Cores.erro,
    );

    final base = ThemeData(colorScheme: cores);
    final textos = base.textTheme.apply(
      bodyColor: Cores.texto,
      displayColor: Cores.texto,
    );

    TextStyle serifa(TextStyle? estilo, double tamanho) {
      return (estilo ?? const TextStyle()).copyWith(
        fontFamily: Fontes.serifa,
        fontSize: tamanho,
        fontWeight: FontWeight.w400,
        height: 1.15,
        letterSpacing: -0.3,
        color: Cores.texto,
      );
    }

    final bordaArredondada = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));

    // Estilos dos componentes partem do texto do tema, para usar a mesma fonte do resto do app.
    final textoBotao = textos.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
    final textoTitulo = textos.titleMedium!.copyWith(
      color: Cores.marinho,
      fontSize: 17,
      fontWeight: FontWeight.w600,
    );
    final textoChip = textos.labelLarge!.copyWith(fontSize: 13, fontWeight: FontWeight.w500);

    return base.copyWith(
      scaffoldBackgroundColor: Cores.fundo,
      canvasColor: Colors.white,
      textTheme: textos.copyWith(
        displaySmall: serifa(textos.displaySmall, 36),
        headlineMedium: serifa(textos.headlineMedium, 30),
        headlineSmall: serifa(textos.headlineSmall, 26),
        titleLarge: serifa(textos.titleLarge, 21),
        titleMedium: textos.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: textos.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
        bodyLarge: textos.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: textos.bodyMedium?.copyWith(height: 1.45),
        bodySmall: textos.bodySmall?.copyWith(color: Cores.textoSuave),
        labelLarge: textos.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: Cores.fundo,
        foregroundColor: Cores.marinho,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textoTitulo,
      ),
      cardTheme: CardThemeData(
        color: Cores.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Cores.borda),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Cores.marinho,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          shape: bordaArredondada,
          textStyle: textoBotao,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Cores.marinho,
          backgroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          side: const BorderSide(color: Cores.borda),
          shape: bordaArredondada,
          textStyle: textoBotao,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Cores.marinho,
          textStyle: textoBotao.copyWith(fontSize: 15),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Cores.marinho,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        extendedTextStyle: textoBotao.copyWith(fontSize: 15),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: Cores.campo,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Cores.marinho, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Cores.erro),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Cores.erro, width: 1.5),
        ),
        labelStyle: const TextStyle(color: Cores.textoSuave),
        floatingLabelStyle: const TextStyle(color: Cores.marinho),
        hintStyle: const TextStyle(color: Cores.textoSuave),
        prefixIconColor: Cores.textoSuave,
        suffixIconColor: Cores.textoSuave,
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (estados) => BorderSide(
            color: estados.contains(WidgetState.selected) ? Cores.marinho : Cores.borda,
          ),
        ),
        color: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected) ? Cores.marinho : Colors.white,
        ),
        labelStyle: textoChip.copyWith(
          color: WidgetStateColor.resolveWith(
            (estados) => estados.contains(WidgetState.selected) ? Colors.white : Cores.texto,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Cores.marinho,
        contentTextStyle: textos.bodyMedium!.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        titleTextStyle: serifa(textos.headlineSmall, 22),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFDCE3EE),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((estados) {
          final selecionada = estados.contains(WidgetState.selected);
          return textos.labelMedium!.copyWith(
            fontWeight: selecionada ? FontWeight.w700 : FontWeight.w500,
            color: selecionada ? Cores.marinho : Cores.textoSuave,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((estados) {
          final selecionada = estados.contains(WidgetState.selected);
          return IconThemeData(color: selecionada ? Cores.marinho : Cores.textoSuave);
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: Cores.marinho),
      dividerTheme: const DividerThemeData(color: Cores.borda, thickness: 1, space: 1),
    );
  }
}
