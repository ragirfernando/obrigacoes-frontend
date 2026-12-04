import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/theme/app_cores.dart';
import 'package:obrigacoes_frontend/core/theme/app_theme.dart';

void main() {
  test('tema usa a paleta da Player Contabilidade', () {
    final tema = AppTheme.claro;

    expect(tema.colorScheme.primary, AppCores.marinho);
    expect(tema.colorScheme.secondary, AppCores.laranja);
    expect(tema.floatingActionButtonTheme.backgroundColor, AppCores.laranja);
    expect(tema.scaffoldBackgroundColor, AppCores.fundo);
    expect(tema.textTheme.bodyMedium?.fontFamily, 'Inter');
  });

  test('paleta bate com os hex do site', () {
    expect(AppCores.marinhoEscuro, const Color(0xFF0A1F44));
    expect(AppCores.marinho, const Color(0xFF1A2B5C));
    expect(AppCores.laranja, const Color(0xFFFFAA00));
    expect(AppCores.laranjaEscuro, const Color(0xFFF88805));
  });
}
