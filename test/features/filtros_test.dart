import 'package:flutter_test/flutter_test.dart';
import 'package:obrigacoes_frontend/core/models/situacao.dart';
import 'package:obrigacoes_frontend/core/utils/datas.dart';
import 'package:obrigacoes_frontend/features/empresa/data/empresa.dart';
import 'package:obrigacoes_frontend/features/usuario/data/usuario.dart';

void main() {
  group('datas', () {
    test('formata ISO e brasileiro com zeros à esquerda', () {
      final data = DateTime(2026, 3, 9);
      expect(dataIso(data), '2026-03-09');
      expect(dataBr(data), '09/03/2026');
    });

    test('dataHoraBr acrescenta hora e minuto com zeros à esquerda', () {
      expect(dataHoraBr(DateTime(2026, 3, 9, 7, 5)), '09/03/2026 07:05');
      expect(dataHoraBr(DateTime(2026, 12, 1, 14, 20)), '01/12/2026 14:20');
    });

    test('periodoInvertido só é verdadeiro quando "até" vem antes de "de"', () {
      final a = DateTime(2026, 3, 9);
      final b = DateTime(2026, 3, 10);
      expect(periodoInvertido(b, a), isTrue);
      expect(periodoInvertido(a, b), isFalse);
      expect(periodoInvertido(a, a), isFalse);
      expect(periodoInvertido(null, a), isFalse);
      expect(periodoInvertido(a, null), isFalse);
    });
  });

  group('EmpresaFiltro', () {
    test('vazio não envia nada e não está ativo', () {
      const filtro = EmpresaFiltro();
      expect(filtro.toQuery(), isEmpty);
      expect(filtro.ativo, isFalse);
      expect(filtro.avancadosAtivos, 0);
    });

    test('conta só os filtros avançados', () {
      final filtro = EmpresaFiltro(
        razaoSocial: 'acme',
        situacao: Situacao.ativo,
        cnpj: '11',
        email: ' ',
        criadoEmDe: DateTime(2026),
      );
      expect(filtro.avancadosAtivos, 2);
      expect(filtro.ativo, isTrue);
    });

    test('detecta período inválido', () {
      final filtro = EmpresaFiltro(
        criadoEmDe: DateTime(2026, 5, 2),
        criadoEmAte: DateTime(2026, 5),
      );
      expect(filtro.periodoInvalido, isTrue);
    });

    test('copyWith limpa campos anuláveis via função', () {
      final filtro = EmpresaFiltro(
        situacao: Situacao.ativo,
        criadoEmDe: DateTime(2026),
      );
      final limpo = filtro.copyWith(
        situacao: () => null,
        criadoEmDe: () => null,
      );
      expect(limpo, const EmpresaFiltro());
    });
  });

  group('UsuarioFiltro', () {
    test('monta a query apenas com campos preenchidos', () {
      final filtro = UsuarioFiltro(
        nome: ' Ana ',
        criadoEmAte: DateTime(2026, 12, 4),
      );
      expect(filtro.toQuery(), {'nome': 'Ana', 'criadoEmAte': '2026-12-04'});
      expect(filtro.avancadosAtivos, 1);
      expect(filtro.ativo, isTrue);
    });

    test('igualdade considera todos os campos', () {
      expect(
        const UsuarioFiltro(email: 'a'),
        isNot(const UsuarioFiltro(email: 'b')),
      );
      expect(const UsuarioFiltro(), const UsuarioFiltro());
    });
  });
}
