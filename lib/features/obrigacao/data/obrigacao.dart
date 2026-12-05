import 'package:flutter/foundation.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';

@immutable
class EmpresaResumo {
  const new({required this.id, required this.razaoSocial});

  factory fromJson(Map<String, dynamic> json) => EmpresaResumo(
    id: json['id'] as int,
    razaoSocial: json['razaoSocial'] as String,
  );

  final int id;
  final String razaoSocial;

  @override
  bool operator ==(Object other) =>
      other is EmpresaResumo &&
      other.id == id &&
      other.razaoSocial == razaoSocial;

  @override
  int get hashCode => Object.hash(id, razaoSocial);
}

@immutable
class ResponsavelResumo {
  const new({required this.id, required this.nome});

  factory fromJson(Map<String, dynamic> json) =>
      ResponsavelResumo(id: json['id'] as int, nome: json['nome'] as String);

  final int id;
  final String nome;

  @override
  bool operator ==(Object other) =>
      other is ResponsavelResumo && other.id == id && other.nome == nome;

  @override
  int get hashCode => Object.hash(id, nome);
}

class Obrigacao {
  const new({
    required this.id,
    required this.titulo,
    required this.dataVencimento,
    required this.status,
    required this.empresa,
    required this.responsavel,
    this.descricao,
    this.criadoEm,
    this.atualizadoEm,
  });

  factory fromJson(Map<String, dynamic> json) => Obrigacao(
    id: json['id'] as int,
    titulo: json['titulo'] as String,
    descricao: json['descricao'] as String?,
    dataVencimento: DateTime.parse(json['dataVencimento'] as String),
    status: StatusObrigacao.fromJson(json['status']),
    empresa: EmpresaResumo.fromJson(json['empresa'] as Map<String, dynamic>),
    responsavel: ResponsavelResumo.fromJson(
      json['responsavel'] as Map<String, dynamic>,
    ),
    criadoEm: _instante(json['criadoEm']),
    atualizadoEm: _instante(json['atualizadoEm']),
  );

  final int id;
  final String titulo;
  final String? descricao;
  final DateTime dataVencimento;
  final StatusObrigacao status;
  final EmpresaResumo empresa;
  final ResponsavelResumo responsavel;
  final DateTime? criadoEm;
  final DateTime? atualizadoEm;

  static DateTime? _instante(Object? valor) =>
      valor is String ? DateTime.tryParse(valor)?.toLocal() : null;
}

class ObrigacaoForm {
  const new({
    required this.titulo,
    required this.dataVencimento,
    required this.empresaId,
    required this.responsavelId,
    this.descricao,
  });

  final String titulo;
  final String? descricao;
  final DateTime dataVencimento;
  final int empresaId;
  final int responsavelId;

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'descricao': (descricao == null || descricao!.isEmpty) ? null : descricao,
    'dataVencimento': dataIso(dataVencimento),
    'empresaId': empresaId,
    'responsavelId': responsavelId,
  };
}

@immutable
class ObrigacaoFiltro {
  const new({
    this.titulo = '',
    this.descricao = '',
    this.status,
    this.empresa,
    this.responsavel,
    this.vencimentoDe,
    this.vencimentoAte,
    this.criadoEmDe,
    this.criadoEmAte,
  });

  final String titulo;
  final String descricao;
  final StatusObrigacao? status;
  // Guardam o nome, e não só o id, para a barra de filtros se reconstruir
  // mostrando o que está filtrado.
  final EmpresaResumo? empresa;
  final ResponsavelResumo? responsavel;
  final DateTime? vencimentoDe;
  final DateTime? vencimentoAte;
  final DateTime? criadoEmDe;
  final DateTime? criadoEmAte;

  bool get ativo =>
      titulo.trim().isNotEmpty ||
      descricao.trim().isNotEmpty ||
      status != null ||
      empresa != null ||
      responsavel != null ||
      vencimentoDe != null ||
      vencimentoAte != null ||
      criadoEmDe != null ||
      criadoEmAte != null;

  bool get periodoInvalido =>
      periodoInvertido(vencimentoDe, vencimentoAte) ||
      periodoInvertido(criadoEmDe, criadoEmAte);

  Map<String, dynamic> toQuery() => {
    if (titulo.trim().isNotEmpty) 'titulo': titulo.trim(),
    if (descricao.trim().isNotEmpty) 'descricao': descricao.trim(),
    if (status != null) 'status': status!.valor,
    if (empresa != null) 'empresaId': empresa!.id,
    if (responsavel != null) 'responsavelId': responsavel!.id,
    if (vencimentoDe != null) 'dataVencimentoDe': dataIso(vencimentoDe!),
    if (vencimentoAte != null) 'dataVencimentoAte': dataIso(vencimentoAte!),
    if (criadoEmDe != null) 'criadoEmDe': dataIso(criadoEmDe!),
    if (criadoEmAte != null) 'criadoEmAte': dataIso(criadoEmAte!),
  };

  @override
  bool operator ==(Object other) =>
      other is ObrigacaoFiltro &&
      other.titulo == titulo &&
      other.descricao == descricao &&
      other.status == status &&
      other.empresa == empresa &&
      other.responsavel == responsavel &&
      other.vencimentoDe == vencimentoDe &&
      other.vencimentoAte == vencimentoAte &&
      other.criadoEmDe == criadoEmDe &&
      other.criadoEmAte == criadoEmAte;

  @override
  int get hashCode => Object.hash(
    titulo,
    descricao,
    status,
    empresa,
    responsavel,
    vencimentoDe,
    vencimentoAte,
    criadoEmDe,
    criadoEmAte,
  );
}
