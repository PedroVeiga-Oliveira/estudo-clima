import 'dart:convert';

import 'package:estudo_clima/features/notas/model/nota_model.dart';
import 'package:estudo_clima/features/notas/repository/notas_repository.dart';
import 'package:estudo_clima/features/notas/service/clima_service.dart';
import 'package:estudo_clima/features/notas/service/midia_service.dart';
import 'package:estudo_clima/features/notas/view/notas_page.dart';
import 'package:estudo_clima/features/notas/viewmodel/notas_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _WidgetFakeRepo implements NotasRepository {
  bool falhar = true;
  List<NotaEstudo> dados = [];

  @override
  Future<ResultadoListaNotas> listarNotas(String uid) async {
    if (falhar) throw Exception('Erro de conexão');
    return ResultadoListaNotas(
      notas: dados,
      veioDoCache: false,
      origemLabel: 'Origem: Firestore (online)',
    );
  }

  @override
  Future<void> criarNota(NotaEstudo nota) async => dados.add(nota);

  @override
  Future<void> atualizarTitulo(String notaId, String novoTitulo) async {}

  @override
  Future<void> removerNota(String notaId) async {}

  @override
  Future<void> removerVinculoAnexoLocal(String uid, NotaEstudo nota) async {}

  @override
  Future<void> invalidarCacheAoSair(String uid) async {}

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('exibe erro, clica em tentar novamente e mostra estado vazio', (
    tester,
  ) async {
    final repo = _WidgetFakeRepo()..falhar = true;
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'current_weather': {'temperature': 21.0},
        }),
        200,
      );
    });
    final vm = NotasViewModel(
      repository: repo,
      climaService: ClimaService(client: client),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NotasPage(
          uid: 'uid-teste',
          viewModel: vm,
          midiaService: MidiaService(),
          onLogout: () {},
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('estado_erro')), findsOneWidget);

    repo.falhar = false;
    await tester.tap(find.byKey(const Key('botao_retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('estado_vazio')), findsOneWidget);
  });
}
