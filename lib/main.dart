import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/app.dart';

void main() {
  runApp(
    ProviderScope(
      // Sem retentativas automáticas: erros da API são exibidos ao usuário,
      // que decide tentar novamente.
      retry: (_, _) => null,
      child: const ObrigacoesApp(),
    ),
  );
}
