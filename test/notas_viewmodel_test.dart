import 'dart:convert';

import 'package:estudo_clima/features/notas/model/nota_model.dart';
import 'package:estudo_clima/features/notas/repository/notas_repository.dart';
import 'package:estudo_clima/features/notas/service/clima_service.dart';
import 'package:estudo_clima/features/notas/viewmodel/notas_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeNotasRepository implements NotasRepository {
  bool deveFalhar = false;
  List<NotaEstudo> itens = [];

  @override
  Future<ResultadoListaNotas> listarNotas(String uid) async {
    if (deveFalhar) throw Exception('Falha simulada');
    return ResultadoListaNotas(
      notas: itens,
      veioDoCache: false,
      origemLabel: 'Origem: Firestore (online)',
    );
  }

  @override
  Future<void> criarNota(NotaEstudo nota) async => itens.add(nota);

  @override
  Future<void> atualizarTitulo(String notaId, String novoTitulo) async {}

  @override
  Future<void> removerNota(String notaId) async =>
      itens.removeWhere((e) => e.id == notaId);

  @override
  Future<void> removerVinculoAnexoLocal(String uid, NotaEstudo nota) async {}

  @override
  Future<void> invalidarCacheAoSair(String uid) async {}

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'transição erro -> tentarNovamente -> sucesso sem manter erro',
    () async {
      final repo = _FakeNotasRepository()..deveFalhar = true;
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'current_weather': {'temperature': 24.5},
          }),
          200,
        );
      });
      final vm = NotasViewModel(
        repository: repo,
        climaService: ClimaService(client: client),
      );

      await vm.carregarTudo('uid-1');
      expect(vm.estado, EstadoTela.erro);
      expect(vm.mensagemErro, isNotNull);

      repo.deveFalhar = false;
      repo.itens = [
        const NotaEstudo(
          id: '1',
          ownerId: 'uid-1',
          titulo: 'Revisão Dart',
          resumoClima: 'Lavras: 24.5°C',
          temAnexoFoto: false,
        ),
      ];

      await vm.tentarNovamente('uid-1');
      expect(vm.estado, EstadoTela.sucesso);
      expect(vm.mensagemErro, isNull);
      expect(vm.notas.length, 1);
    },
  );

  test('ClimaService converte resposta válida e trata timeout', () async {
    final okClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'current_weather': {'temperature': 22.0},
        }),
        200,
      );
    });
    final okService = ClimaService(client: okClient);
    final resumo = await okService.buscarClima(cidade: 'Lavras');
    expect(resumo.temperaturaC, 22.0);

    final slowClient = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return http.Response('{}', 200);
    });
    final slowService = ClimaService(
      client: slowClient,
      timeout: const Duration(milliseconds: 50),
    );
    expect(
      () => slowService.buscarClima(cidade: 'Lavras'),
      throwsA(isA<Exception>()),
    );
  });
}
