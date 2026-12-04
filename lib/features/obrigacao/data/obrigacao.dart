import 'package:flutter/foundation.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/obrigacao/data/status_obrigacao.dart';

class EmpresaResumo {
  const new({required this.id, required this.razaoSocial});

  factory fromJson(Map<String, dynamic> json) => EmpresaResumo(
    id: json['id'] as int,
    razaoSocial: json['razaoSocial'] as String,
  );

  final int id;
  final String razaoSocial;
}

class ResponsavelResumo {
  const new({required this.id, required this.nome});

  factory fromJson(Map<String, dynamic> json) =>
      ResponsavelResumo(id: json['id'] as int, nome: json['nome'] as String);

  final int id;
  final String nome;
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
    this.status,
    this.empresaId,
    this.responsavelId,
    this.vencimentoDe,
    this.vencimentoAte,
  });

  final String titulo;
  final StatusObrigacao? status;
  final int? empresaId;
  final int? responsavelId;
  final DateTime? vencimentoDe;
  final DateTime? vencimentoAte;

  bool get ativo =>
      titulo.trim().isNotEmpty ||
      status != null ||
      empresaId != null ||
      responsavelId != null ||
      vencimentoDe != null ||
      vencimentoAte != null;

  bool get periodoInvalido => periodoInvertido(vencimentoDe, vencimentoAte);

  Map<String, dynamic> toQuery() => {
    if (titulo.trim().isNotEmpty) 'titulo': titulo.trim(),
    if (status != null) 'status': status!.valor,
    if (empresaId != null) 'empresaId': empresaId,
    if (responsavelId != null) 'responsavelId': responsavelId,
    if (vencimentoDe != null) 'dataVencimentoDe': dataIso(vencimentoDe!),
    if (vencimentoAte != null) 'dataVencimentoAte': dataIso(vencimentoAte!),
  };

  @override
  bool operator ==(Object other) =>
      other is ObrigacaoFiltro &&
      other.titulo == titulo &&
      other.status == status &&
      other.empresaId == empresaId &&
      other.responsavelId == responsavelId &&
      other.vencimentoDe == vencimentoDe &&
      other.vencimentoAte == vencimentoAte;

  @override
  int get hashCode => Object.hash(
    titulo,
    status,
    empresaId,
    responsavelId,
    vencimentoDe,
    vencimentoAte,
  );
}
