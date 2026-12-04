import 'package:flutter/foundation.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';

class Usuario {
  const new({
    required this.id,
    required this.nome,
    required this.email,
    required this.situacao,
    this.criadoEm,
    this.atualizadoEm,
  });

  factory fromJson(Map<String, dynamic> json) => Usuario(
    id: json['id'] as int,
    nome: json['nome'] as String,
    email: json['email'] as String,
    situacao: Situacao.fromJson(json['situacao']),
    criadoEm: _data(json['criadoEm']),
    atualizadoEm: _data(json['atualizadoEm']),
  );

  final int id;
  final String nome;
  final String email;
  final Situacao situacao;
  final DateTime? criadoEm;
  final DateTime? atualizadoEm;

  static DateTime? _data(Object? valor) =>
      valor is String ? DateTime.tryParse(valor)?.toLocal() : null;
}

class UsuarioForm {
  const new({required this.nome, required this.email});

  final String nome;
  final String email;

  Map<String, dynamic> toJson() => {'nome': nome, 'email': email};
}

@immutable
class UsuarioFiltro {
  const new({
    this.nome = '',
    this.email = '',
    this.situacao,
    this.criadoEmDe,
    this.criadoEmAte,
  });

  final String nome;
  final String email;
  final Situacao? situacao;
  final DateTime? criadoEmDe;
  final DateTime? criadoEmAte;

  int get avancadosAtivos =>
      (email.trim().isNotEmpty ? 1 : 0) +
      (criadoEmDe != null ? 1 : 0) +
      (criadoEmAte != null ? 1 : 0);

  bool get ativo =>
      nome.trim().isNotEmpty || situacao != null || avancadosAtivos > 0;

  bool get periodoInvalido => periodoInvertido(criadoEmDe, criadoEmAte);

  Map<String, dynamic> toQuery() => {
    if (nome.trim().isNotEmpty) 'nome': nome.trim(),
    if (email.trim().isNotEmpty) 'email': email.trim(),
    if (situacao != null) 'situacao': situacao!.valor,
    if (criadoEmDe != null) 'criadoEmDe': dataIso(criadoEmDe!),
    if (criadoEmAte != null) 'criadoEmAte': dataIso(criadoEmAte!),
  };

  UsuarioFiltro copyWith({
    String? nome,
    String? email,
    Situacao? Function()? situacao,
    DateTime? Function()? criadoEmDe,
    DateTime? Function()? criadoEmAte,
  }) => UsuarioFiltro(
    nome: nome ?? this.nome,
    email: email ?? this.email,
    situacao: situacao != null ? situacao() : this.situacao,
    criadoEmDe: criadoEmDe != null ? criadoEmDe() : this.criadoEmDe,
    criadoEmAte: criadoEmAte != null ? criadoEmAte() : this.criadoEmAte,
  );

  @override
  bool operator ==(Object other) =>
      other is UsuarioFiltro &&
      other.nome == nome &&
      other.email == email &&
      other.situacao == situacao &&
      other.criadoEmDe == criadoEmDe &&
      other.criadoEmAte == criadoEmAte;

  @override
  int get hashCode =>
      Object.hash(nome, email, situacao, criadoEmDe, criadoEmAte);
}
