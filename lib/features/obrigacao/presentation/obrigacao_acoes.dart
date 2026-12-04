import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obrigacoes_frontend/core/http/api_exception.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';
import 'package:obrigacoes_frontend/shared/widgets/feedback.dart';

Future<bool> avancarStatus(
  BuildContext context,
  WidgetRef ref,
  Obrigacao obrigacao,
) async {
  final proximo = obrigacao.status.proximo;
  if (proximo == null) return false;

  final confirmado = await confirmar(
    context,
    titulo: 'Avançar status',
    mensagem:
        '"${obrigacao.titulo}" passará de ${obrigacao.status.rotulo} para '
        '${proximo.rotulo}. Não será possível voltar.',
    confirmar: 'Avançar',
  );
  if (!confirmado || !context.mounted) return false;

  try {
    await ref
        .read(obrigacaoRepositoryProvider)
        .alterarStatus(obrigacao.id, proximo);
    if (context.mounted) {
      mostrarSucesso(context, 'Status atualizado para ${proximo.rotulo}.');
    }
    return true;
  } on ApiException catch (erro) {
    if (context.mounted) mostrarErro(context, erro.mensagem);
    return false;
  }
}
