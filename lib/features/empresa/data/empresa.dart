import 'package:flutter/foundation.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/cnpj.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';

class Empresa {
  const new({
    required this.id,
    required this.razaoSocial,
    required this.cnpj,
    required this.situacao,
    this.email,
    this.criadoEm,
    this.atualizadoEm,
  });

  factory fromJson(Map<String, dynamic> json) => Empresa(
    id: json['id'] as int,
    razaoSocial: json['razaoSocial'] as String,
    cnpj: json['cnpj'] as String,
    email: json['email'] as String?,
    situacao: Situacao.fromJson(json['situacao']),
    criadoEm: _data(json['criadoEm']),
    atualizadoEm: _data(json['atualizadoEm']),
  );

  final int id;
  final String razaoSocial;

  final String cnpj;
  final String? email;
  final Situacao situacao;
  final DateTime? criadoEm;
  final DateTime? atualizadoEm;

  static DateTime? _data(Object? valor) =>
      valor is String ? DateTime.tryParse(valor)?.toLocal() : null;
}

class EmpresaForm {
  const new({required this.razaoSocial, required this.cnpj, this.email});

  final String razaoSocial;
  final String cnpj;
  final String? email;

  Map<String, dynamic> toJson() => {
    'razaoSocial': razaoSocial,
    'cnpj': cnpj,
    'email': (email == null || email!.isEmpty) ? null : email,
  };
}

@immutable
class EmpresaFiltro {
  const new({
    this.razaoSocial = '',
    this.cnpj = '',
    this.email = '',
    this.situacao,
    this.criadoEmDe,
    this.criadoEmAte,
  });

  final String razaoSocial;

  final String cnpj;
  final String email;
  final Situacao? situacao;
  final DateTime? criadoEmDe;
  final DateTime? criadoEmAte;

  int get avancadosAtivos =>
      (cnpj.trim().isNotEmpty ? 1 : 0) +
      (email.trim().isNotEmpty ? 1 : 0) +
      (criadoEmDe != null ? 1 : 0) +
      (criadoEmAte != null ? 1 : 0);

  bool get ativo =>
      razaoSocial.trim().isNotEmpty || situacao != null || avancadosAtivos > 0;

  bool get periodoInvalido => periodoInvertido(criadoEmDe, criadoEmAte);

  Map<String, dynamic> toQuery() => {
    if (razaoSocial.trim().isNotEmpty) 'razaoSocial': razaoSocial.trim(),
    if (somenteDigitosCnpj(cnpj).isNotEmpty) 'cnpj': somenteDigitosCnpj(cnpj),
    if (email.trim().isNotEmpty) 'email': email.trim(),
    if (situacao != null) 'situacao': situacao!.valor,
    if (criadoEmDe != null) 'criadoEmDe': dataIso(criadoEmDe!),
    if (criadoEmAte != null) 'criadoEmAte': dataIso(criadoEmAte!),
  };

  EmpresaFiltro copyWith({
    String? razaoSocial,
    String? cnpj,
    String? email,
    Situacao? Function()? situacao,
    DateTime? Function()? criadoEmDe,
    DateTime? Function()? criadoEmAte,
  }) => EmpresaFiltro(
    razaoSocial: razaoSocial ?? this.razaoSocial,
    cnpj: cnpj ?? this.cnpj,
    email: email ?? this.email,
    situacao: situacao != null ? situacao() : this.situacao,
    criadoEmDe: criadoEmDe != null ? criadoEmDe() : this.criadoEmDe,
    criadoEmAte: criadoEmAte != null ? criadoEmAte() : this.criadoEmAte,
  );

  @override
  bool operator ==(Object other) =>
      other is EmpresaFiltro &&
      other.razaoSocial == razaoSocial &&
      other.cnpj == cnpj &&
      other.email == email &&
      other.situacao == situacao &&
      other.criadoEmDe == criadoEmDe &&
      other.criadoEmAte == criadoEmAte;

  @override
  int get hashCode =>
      Object.hash(razaoSocial, cnpj, email, situacao, criadoEmDe, criadoEmAte);
}
