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

class _FakeE2ERepository implements NotasRepository {
  final List<NotaEstudo> _itens = [];
  int _seq = 1;

  @override
  Future<ResultadoListaNotas> listarNotas(String uid) async {
    return ResultadoListaNotas(
      notas: List<NotaEstudo>.from(_itens),
      veioDoCache: false,
      origemLabel: 'Origem: Ambiente de teste isolado',
    );
  }

  @override
  Future<void> criarNota(NotaEstudo nota) async {
    _itens.add(
      NotaEstudo(
        id: 'e2e-${_seq++}',
        ownerId: nota.ownerId,
        titulo: nota.titulo,
        resumoClima: nota.resumoClima,
        temAnexoFoto: nota.temAnexoFoto,
        caminhoAnexoLocal: nota.caminhoAnexoLocal,
      ),
    );
  }

  @override
  Future<void> atualizarTitulo(String notaId, String novoTitulo) async {
    final idx = _itens.indexWhere((e) => e.id == notaId);
    if (idx != -1) {
      _itens[idx] = _itens[idx].copyWith(titulo: novoTitulo);
    }
  }

  @override
  Future<void> removerNota(String notaId) async {
    _itens.removeWhere((e) => e.id == notaId);
  }

  @override
  Future<void> removerVinculoAnexoLocal(String uid, NotaEstudo nota) async {}

  @override
  Future<void> invalidarCacheAoSair(String uid) async {
    _itens.clear();
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'jornada E2E: cria item E2E - revisar, verifica na lista e remove ao final',
    (tester) async {
      final repo = _FakeE2ERepository();
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'current_weather': {'temperature': 23.5},
          }),
          200,
        );
      });
      final vm = NotasViewModel(
        repository: repo,
        climaService: ClimaService(client: client),
        midiaService: MidiaService(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: NotasPage(
            uid: 'uid-e2e',
            viewModel: vm,
            midiaService: MidiaService(),
            onLogout: () {},
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byKey(const Key('estado_vazio')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('campo_titulo_nota')),
        'E2E - revisar',
      );
      await tester.tap(find.byKey(const Key('botao_salvar_nota')));
      await tester.pumpAndSettle();

      expect(find.text('E2E - revisar'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();

      expect(find.text('E2E - revisar'), findsNothing);
      expect(find.byKey(const Key('estado_vazio')), findsOneWidget);
    },
  );
}
