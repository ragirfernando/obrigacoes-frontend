import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obrigacoes_frontend/core/config/env.dart';

final dioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      // Vazio por padrão (mesma origem); só muda com --dart-define.
      // ignore: avoid_redundant_argument_values
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  ),
);
