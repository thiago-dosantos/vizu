import 'package:google_maps_flutter/google_maps_flutter.dart';

class HeatmapHelper {
  static Set<WeightedLatLng> gerarPontos(
    List<Map<String, dynamic>> ocorrencias,
  ) {
    return ocorrencias.map((o) {
      final lat = o['latitude'] as double;
      final lng = o['longitude'] as double;
      final tipo = (o['tipo'] as String).toLowerCase();

      final peso = _pesoParaTipo(tipo);

      return WeightedLatLng(LatLng(lat, lng), weight: peso);
    }).toSet();
  }

  static double _pesoParaTipo(String tipo) {
    switch (tipo) {
      case 'assalto':
        return 3.0;
      case 'tentativa':
        return 2.0;
      case 'furto':
        return 1.5;
      default:
        return 1.0;
    }
  }
}
