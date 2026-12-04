import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';

abstract final class AppTheme {
  static const _raio = BorderRadius.all(Radius.circular(8));

  static ThemeData get claro {
    final esquema = ColorScheme.fromSeed(seedColor: AppCores.marinho).copyWith(
      primary: AppCores.marinho,
      onPrimary: Colors.white,
      secondary: AppCores.laranja,
      onSecondary: AppCores.marinhoEscuro,
      secondaryContainer: AppCores.laranja.withValues(alpha: 0.2),
      onSecondaryContainer: AppCores.marinhoEscuro,
      tertiary: AppCores.laranjaEscuro,
      surface: Colors.white,
      onSurface: AppCores.marinhoEscuro,
      outline: const Color(0xFF94A3B8),
      outlineVariant: AppCores.borda,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppCores.fundo,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppCores.marinhoEscuro,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: AppCores.borda)),
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppCores.marinhoEscuro,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppCores.laranja,
        foregroundColor: AppCores.marinhoEscuro,
        extendedTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppCores.marinho,
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: _raio),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppCores.marinho),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (estados) => estados.contains(WidgetState.selected)
                ? AppCores.laranja.withValues(alpha: 0.25)
                : Colors.white,
          ),
          foregroundColor: const WidgetStatePropertyAll(AppCores.marinhoEscuro),
          side: const WidgetStatePropertyAll(BorderSide(color: AppCores.borda)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: _raio),
        enabledBorder: OutlineInputBorder(
          borderRadius: _raio,
          borderSide: BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: _raio,
          borderSide: BorderSide(color: AppCores.laranja, width: 2),
        ),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: _raio,
          side: BorderSide(color: AppCores.borda),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: _raio),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppCores.marinhoEscuro,
        contentTextStyle: TextStyle(fontFamily: 'Inter', color: Colors.white),
        actionTextColor: AppCores.laranja,
        shape: RoundedRectangleBorder(borderRadius: _raio),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppCores.laranja,
      ),
      dividerTheme: const DividerThemeData(color: AppCores.borda),
    );
  }
}
