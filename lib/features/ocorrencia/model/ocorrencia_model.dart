class OcorrenciaModel {
  final int? id;
  final String titulo;
  final String descricao;
  final String tipo;
  final double latitude;
  final double longitude;
  final String dataOcorrencia;
  final String criadoEm;

  OcorrenciaModel({
    this.id,
    required this.titulo,
    required this.descricao,
    required this.tipo,
    required this.latitude,
    required this.longitude,
    required this.dataOcorrencia,
    required this.criadoEm,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'tipo': tipo,
      'latitude': latitude,
      'longitude': longitude,
      'data_ocorrencia': dataOcorrencia,
      'criado_em': criadoEm,
    };
  }

  factory OcorrenciaModel.fromMap(Map<String, dynamic> map) {
    return OcorrenciaModel(
      id: map['id'],
      titulo: map['titulo'],
      descricao: map['descricao'],
      tipo: map['tipo'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      dataOcorrencia: map['data_ocorrencia'],
      criadoEm: map['criado_em'],
    );
  }
}
