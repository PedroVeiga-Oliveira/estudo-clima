import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/nota_model.dart';

class ResultadoListaNotas {
  final List<NotaEstudo> notas;
  final bool veioDoCache;
  final String origemLabel;

  const ResultadoListaNotas({
    required this.notas,
    required this.veioDoCache,
    required this.origemLabel,
  });
}

class NotasRepository {
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  NotasRepository({
    required FirebaseFirestore firestore,
    required SharedPreferences prefs,
  }) : _firestore = firestore,
       _prefs = prefs;

  String _chaveCache(String uid) => 'cache_notas_$uid';
  String _chaveAtualizadoEm(String uid) => 'cache_notas_em_$uid';
  String _chaveAnexos(String uid) => 'anexos_notas_$uid';

  Future<ResultadoListaNotas> listarNotas(String uid) async {
    final anexosLocais = _lerMapaAnexos(uid);
    try {
      final snapshot = await _firestore
          .collection('notas')
          .where('ownerId', isEqualTo: uid)
          .get();

      final lista = snapshot.docs.map((doc) {
        final data = doc.data();
        final titulo = (data['titulo'] ?? '').toString();
        final chaveNota = _chaveIdentificadorNota(doc.id, titulo);
        return NotaEstudo.fromMap(
          doc.id,
          data,
          caminhoAnexoLocal: anexosLocais[chaveNota],
        );
      }).toList();

      await _salvarCache(uid, lista);
      return ResultadoListaNotas(
        notas: lista,
        veioDoCache: false,
        origemLabel: 'Origem: Firestore (online)',
      );
    } catch (_) {
      final cached = _lerCache(uid, anexosLocais);
      if (cached != null) {
        final atualizadoEm =
            _prefs.getString(_chaveAtualizadoEm(uid)) ??
            'horário não registrado';
        return ResultadoListaNotas(
          notas: cached,
          veioDoCache: true,
          origemLabel:
              'Origem: Cache local offline (atualizado em $atualizadoEm)',
        );
      }
      throw Exception('Não foi possível carregar suas notas.');
    }
  }

  Future<void> criarNota(NotaEstudo nota) async {
    final docRef = await _firestore.collection('notas').add(nota.toMap());
    if (nota.temAnexoFoto &&
        nota.caminhoAnexoLocal != null &&
        nota.caminhoAnexoLocal!.isNotEmpty) {
      await _registrarAnexoLocal(
        nota.ownerId,
        docRef.id,
        nota.titulo,
        nota.caminhoAnexoLocal!,
      );
    }
  }

  Future<void> atualizarTitulo(String notaId, String novoTitulo) async {
    await _firestore.collection('notas').doc(notaId).update({
      'titulo': novoTitulo,
    });
  }

  Future<void> removerNota(String notaId) async {
    await _firestore.collection('notas').doc(notaId).delete();
  }

  Future<void> removerVinculoAnexoLocal(String uid, NotaEstudo nota) async {
    final mapa = _lerMapaAnexos(uid);
    mapa.remove(_chaveIdentificadorNota(nota.id, nota.titulo));
    mapa.remove(nota.id);
    await _prefs.setString(_chaveAnexos(uid), jsonEncode(mapa));
  }

  Future<void> invalidarCacheAoSair(String uid) async {
    await _prefs.remove(_chaveCache(uid));
    await _prefs.remove(_chaveAtualizadoEm(uid));
    await _prefs.remove(_chaveAnexos(uid));
  }

  String _chaveIdentificadorNota(String id, String titulo) => '$id::$titulo';

  Future<void> _registrarAnexoLocal(
    String uid,
    String docId,
    String titulo,
    String caminhoLocal,
  ) async {
    final mapa = _lerMapaAnexos(uid);
    mapa[_chaveIdentificadorNota(docId, titulo)] = caminhoLocal;
    await _prefs.setString(_chaveAnexos(uid), jsonEncode(mapa));
  }

  Map<String, String> _lerMapaAnexos(String uid) {
    final raw = _prefs.getString(_chaveAnexos(uid));
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
  }

  Future<void> _salvarCache(String uid, List<NotaEstudo> lista) async {
    final payload = jsonEncode(
      lista.map((e) => {'id': e.id, ...e.toMap()}).toList(),
    );
    final agora = DateTime.now().toIso8601String();
    await _prefs.setString(_chaveCache(uid), payload);
    await _prefs.setString(_chaveAtualizadoEm(uid), agora);
  }

  List<NotaEstudo>? _lerCache(String uid, Map<String, String> anexosLocais) {
    final raw = _prefs.getString(_chaveCache(uid));
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final id = (map['id'] ?? '').toString();
      final titulo = (map['titulo'] ?? '').toString();
      return NotaEstudo.fromMap(
        id,
        map,
        caminhoAnexoLocal: anexosLocais[_chaveIdentificadorNota(id, titulo)],
      );
    }).toList();
  }
}
