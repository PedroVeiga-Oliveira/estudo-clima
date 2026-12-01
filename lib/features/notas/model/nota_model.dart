class ClimaResumo {
  final String cidade;
  final double temperaturaC;
  final String descricao;

  const ClimaResumo({
    required this.cidade,
    required this.temperaturaC,
    required this.descricao,
  });

  factory ClimaResumo.fromJson(Map<String, dynamic> json, String cidade) {
    final current = json['current_weather'];
    if (current is! Map<String, dynamic> || current['temperature'] is! num) {
      throw const FormatException('Resposta de clima inválida');
    }
    return ClimaResumo(
      cidade: cidade,
      temperaturaC: (current['temperature'] as num).toDouble(),
      descricao: 'Condição atual registrada',
    );
  }
}

class NotaEstudo {
  final String id;
  final String ownerId;
  final String titulo;
  final String resumoClima;
  final bool temAnexoFoto;
  final String? caminhoAnexoLocal;

  const NotaEstudo({
    required this.id,
    required this.ownerId,
    required this.titulo,
    required this.resumoClima,
    required this.temAnexoFoto,
    this.caminhoAnexoLocal,
  });

  NotaEstudo copyWith({
    String? id,
    String? ownerId,
    String? titulo,
    String? resumoClima,
    bool? temAnexoFoto,
    String? caminhoAnexoLocal,
    bool limparAnexo = false,
  }) {
    return NotaEstudo(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      titulo: titulo ?? this.titulo,
      resumoClima: resumoClima ?? this.resumoClima,
      temAnexoFoto: temAnexoFoto ?? this.temAnexoFoto,
      caminhoAnexoLocal: limparAnexo
          ? null
          : (caminhoAnexoLocal ?? this.caminhoAnexoLocal),
    );
  }

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'titulo': titulo,
    'resumoClima': resumoClima,
    'temAnexoFoto': temAnexoFoto,
  };

  factory NotaEstudo.fromMap(
    String id,
    Map<String, dynamic> map, {
    String? caminhoAnexoLocal,
  }) {
    return NotaEstudo(
      id: id,
      ownerId: (map['ownerId'] ?? '').toString(),
      titulo: (map['titulo'] ?? '').toString(),
      resumoClima: (map['resumoClima'] ?? 'Sem clima').toString(),
      temAnexoFoto: map['temAnexoFoto'] == true,
      caminhoAnexoLocal: caminhoAnexoLocal,
    );
  }
}
