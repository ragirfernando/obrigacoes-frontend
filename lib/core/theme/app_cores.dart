import 'package:material_ui/material_ui.dart';

/// Paleta da identidade visual da Player Contabilidade
/// (extraída do CSS de https://playercontabilidade.com).
abstract final class AppCores {
  static const marinhoEscuro = Color(0xFF0A1F44);

  static const marinhoProfundo = Color(0xFF0B2737);

  static const marinho = Color(0xFF1A2B5C);

  static const laranja = Color(0xFFFFAA00);

  static const laranjaEscuro = Color(0xFFF88805);

  static const bronze = Color(0xFF925003);

  static const fundo = Color(0xFFF5F7FA);

  static const borda = Color(0xFFE2E8F0);

  static const gradienteMarinho = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [marinhoEscuro, marinhoProfundo],
  );

  static const gradienteLaranja = LinearGradient(
    colors: [laranja, laranjaEscuro],
  );
}
