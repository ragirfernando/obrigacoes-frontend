// O tipo dos providers com family é interno do Riverpod (não exportado).
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/utils/arquivos.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/anexo_repository.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/obrigacao_repository.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario_repository.dart';

final empresasOpcoesProvider = FutureProvider.autoDispose
    .family<List<Empresa>, bool>(
      (ref, apenasAtivas) => ref
          .watch(empresaRepositoryProvider)
          .listarOpcoes(apenasAtivos: apenasAtivas),
    );

final usuariosOpcoesProvider = FutureProvider.autoDispose
    .family<List<Usuario>, bool>(
      (ref, apenasAtivos) => ref
          .watch(usuarioRepositoryProvider)
          .listarOpcoes(apenasAtivos: apenasAtivos),
    );

final obrigacaoProvider = FutureProvider.autoDispose.family<Obrigacao, int>(
  (ref, id) => ref.watch(obrigacaoRepositoryProvider).buscar(id),
);

final anexosProvider = FutureProvider.autoDispose.family<List<Anexo>, int>(
  (ref, obrigacaoId) => ref.watch(anexoRepositoryProvider).listar(obrigacaoId),
);

final seletorArquivosProvider =
    Provider<Future<List<ArquivoEscolhido>> Function()>(
      (_) => escolherArquivos,
    );

final baixarArquivoProvider = Provider<void Function(String url)>(
  (_) => baixarArquivo,
);
