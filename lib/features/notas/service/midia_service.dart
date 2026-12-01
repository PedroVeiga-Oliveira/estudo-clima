import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class ResultadoMidia {
  final bool selecionouFoto;
  final String mensagem;
  final bool oferecerConfiguracoes;
  final String? caminhoAnexo;

  const ResultadoMidia({
    required this.selecionouFoto,
    required this.mensagem,
    this.oferecerConfiguracoes = false,
    this.caminhoAnexo,
  });
}

class MidiaService {
  final ImagePicker _picker;

  MidiaService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  Future<ResultadoMidia> escolherFotoGaleria() async {
    try {
      final XFile? arquivo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (arquivo == null) {
        return const ResultadoMidia(
          selecionouFoto: false,
          mensagem: 'Seleção cancelada ou permissão negada. Você pode salvar sem foto ou abrir Configurações.',
          oferecerConfiguracoes: true,
        );
      }

      return ResultadoMidia(
        selecionouFoto: true,
        mensagem:
            'Foto vinculada apenas a esta nota (descartada ao excluir a nota).',
        caminhoAnexo: arquivo.path,
      );
    } catch (_) {
      return const ResultadoMidia(
        selecionouFoto: false,
        mensagem: 'Recurso de imagem indisponível ou negado. Continue salvando sem foto ou abra Configurações.',
        oferecerConfiguracoes: true,
      );
    }
  }

  Future<void> descartarArquivoSeExistir(String? caminho) async {
    if (caminho == null || caminho.isEmpty) return;
    try {
      final file = File(caminho);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
    }
  }

  Future<bool> abrirConfiguracoesApp() async {
    final uri = Uri.parse('app-settings:');
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    return false;
  }

  String mensagemAoRetornarDasConfiguracoes() {
    return 'Retorno das Configurações: toque em "Escolher foto" para tentar novamente ou salve sem foto.';
  }

  void registrarCicloDeVida(AppLifecycleState state) {

  }
}
