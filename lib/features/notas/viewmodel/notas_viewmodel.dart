import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../model/nota_model.dart';
import '../repository/notas_repository.dart';
import '../service/clima_service.dart';
import '../service/midia_service.dart';

enum EstadoTela { loading, sucesso, vazio, erro }

class NotasViewModel extends ChangeNotifier {
  final NotasRepository _repository;
  final ClimaService _climaService;
  final MidiaService? _midiaService;

  NotasViewModel({
    required this._repository,
    required this._climaService,
    this._midiaService,
  });

  EstadoTela estado = EstadoTela.loading;
  List<NotaEstudo> notas = [];
  ClimaResumo? clima;
  bool veioDoCache = false;
  String? origemLabel;
  String? mensagemErro;
  int _requisicaoAtual = 0;

  String _traduzirErro(Object e) {
    if (e is FirebaseException) {
      switch (e.code) {
        case 'permission-denied':
          return 'Acesso negado pelas regras de segurança do Firestore.';
        case 'unavailable':
          return 'Serviço indisponível. Verifique sua conexão com a internet.';
        case 'unauthenticated':
          return 'Sessão expirada. Faça login novamente.';
        default:
          return 'Erro no banco de dados (${e.code}).';
      }
    }
    final texto = e.toString().replaceFirst('Exception: ', '');
    if (texto.contains('SocketException') ||
        texto.contains('Failed host lookup') ||
        texto.contains('network')) {
      return 'Sem conexão com a internet. Verifique sua rede e tente novamente.';
    }
    return texto;
  }

  Future<void> carregarTudo(String uid) async {
    final tokenRequisicao = ++_requisicaoAtual;
    estado = EstadoTela.loading;
    mensagemErro = null;
    notifyListeners();

    try {
      final resultado = await _repository.listarNotas(uid);
      if (tokenRequisicao != _requisicaoAtual) return;

      notas = resultado.notas;
      veioDoCache = resultado.veioDoCache;
      origemLabel = resultado.origemLabel;

      try {
        clima = await _climaService.buscarClima(cidade: 'Lavras');
      } catch (_) {
        clima = null;
      }
      if (tokenRequisicao != _requisicaoAtual) return;

      estado = notas.isEmpty ? EstadoTela.vazio : EstadoTela.sucesso;
    } catch (e) {
      if (tokenRequisicao != _requisicaoAtual) return;
      mensagemErro = _traduzirErro(e);
      estado = EstadoTela.erro;
    }
    notifyListeners();
  }

  Future<void> tentarNovamente(String uid) => carregarTudo(uid);

  Future<void> adicionarNota({
    required String uid,
    required String titulo,
    required bool temAnexoFoto,
    String? caminhoAnexoLocal,
  }) async {
    final climaTexto = clima != null
        ? '${clima!.cidade}: ${clima!.temperaturaC.toStringAsFixed(1)}°C'
        : 'Clima indisponível';

    await _repository.criarNota(
      NotaEstudo(
        id: '',
        ownerId: uid,
        titulo: titulo.trim(),
        resumoClima: climaTexto,
        temAnexoFoto: temAnexoFoto,
        caminhoAnexoLocal: caminhoAnexoLocal,
      ),
    );
    await carregarTudo(uid);
  }

  Future<void> editarTitulo(String uid, String id, String novoTitulo) async {
    await _repository.atualizarTitulo(id, novoTitulo.trim());
    await carregarTudo(uid);
  }

  Future<void> excluirNota(String uid, NotaEstudo nota) async {
    await _midiaService?.descartarArquivoSeExistir(nota.caminhoAnexoLocal);
    await _repository.removerVinculoAnexoLocal(uid, nota);
    await _repository.removerNota(nota.id);
    await carregarTudo(uid);
  }

  Future<void> prepararLogout(String uid) async {
    await _repository.invalidarCacheAoSair(uid);
  }
}