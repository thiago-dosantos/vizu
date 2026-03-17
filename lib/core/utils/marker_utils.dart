import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MarkerUtils {
  static final Map<String, BitmapDescriptor> _cache = {};

  static Future<BitmapDescriptor> criarMarkerPersonalizado({
    required String tipo,
  }) async {
    final tipoNormalizado = tipo.toLowerCase().trim();

    if (_cache.containsKey(tipoNormalizado)) {
      return _cache[tipoNormalizado]!;
    }

    try {
      final config = _configParaTipo(tipoNormalizado);
      final descriptor = await _desenharMarker(
        cor: config['cor'] as Color,
        icone: config['icone'] as IconData,
      );

      _cache[tipoNormalizado] = descriptor;

      return descriptor;
    } catch (e) {
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  static Map<String, dynamic> _configParaTipo(String tipo) {
    switch (tipo) {
      case 'assalto':
        return {'cor': Colors.red.shade900, 'icone': FontAwesomeIcons.gun};
      case 'tentativa':
        return {'cor': Colors.orange.shade800, 'icone': FontAwesomeIcons.hand};
      case 'furto':
        return {'cor': Colors.amber.shade900, 'icone': FontAwesomeIcons.mask};
      default:
        return {
          'cor': Colors.blueGrey,
          'icone': FontAwesomeIcons.circleExclamation,
        };
    }
  }

  static Future<BitmapDescriptor> _desenharMarker({
    required Color cor,
    required IconData icone,
  }) async {
    // Tamanhos reduzidos - apenas o ícone
    const double largura = 36; // Tamanho ideal para ícone
    const double altura = 36;
    const double raio = 8;
    const double pontaAltura = 6;
    const double alturaTotal = altura + pontaAltura;

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      // Pinturas
      final paintFundo = Paint()..color = cor;
      final paintBorda = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      // Sombra mais suave
      final paintSombra = Paint()
        ..color = Colors.black.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      // Desenhar sombra
      final pathSombra = _criarPathBalao(
        largura: largura,
        altura: altura,
        raio: raio,
        pontaAltura: pontaAltura,
        offsetY: 1.5,
      );
      canvas.drawPath(pathSombra, paintSombra);

      // Desenhar corpo principal
      final path = _criarPathBalao(
        largura: largura,
        altura: altura,
        raio: raio,
        pontaAltura: pontaAltura,
      );
      canvas.drawPath(path, paintFundo);
      canvas.drawPath(path, paintBorda);

      // Desenhar apenas o ícone (sem label)
      final textStyleIcone = TextStyle(
        fontFamily: icone.fontFamily,
        fontSize: 20, // Ícone um pouco maior já que não tem label
        color: Colors.white,
        package: 'font_awesome_flutter',
      );

      final iconePainter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icone.codePoint),
          style: textStyleIcone,
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );

      iconePainter.layout();

      // Centralizar o ícone verticalmente
      final iconeX = (largura - iconePainter.width) / 2;
      final iconeY = (altura - iconePainter.height) / 2;

      iconePainter.paint(canvas, Offset(iconeX, iconeY));

      final picture = recorder.endRecording();

      final imagem = await picture.toImage(
        largura.toInt(),
        alturaTotal.toInt(),
      );

      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);

      if (bytes == null) {
        throw Exception('Falha ao gerar bytes da imagem');
      }

      return BitmapDescriptor.bytes(bytes.buffer.asUint8List());
    } catch (e) {
      rethrow;
    }
  }

  static Path _criarPathBalao({
    required double largura,
    required double altura,
    required double raio,
    required double pontaAltura,
    double offsetY = 0,
  }) {
    final path = Path();

    path.moveTo(raio, offsetY);
    path.lineTo(largura - raio, offsetY);
    path.quadraticBezierTo(largura, offsetY, largura, raio + offsetY);
    path.lineTo(largura, altura - raio + offsetY);
    path.quadraticBezierTo(
      largura,
      altura + offsetY,
      largura - raio,
      altura + offsetY,
    );
    path.lineTo(largura / 2 + 6, altura + offsetY);
    path.lineTo(largura / 2, altura + pontaAltura + offsetY);
    path.lineTo(largura / 2 - 6, altura + offsetY);
    path.lineTo(raio, altura + offsetY);
    path.quadraticBezierTo(0, altura + offsetY, 0, altura - raio + offsetY);
    path.lineTo(0, raio + offsetY);
    path.quadraticBezierTo(0, offsetY, raio, offsetY);
    path.close();
    return path;
  }

  static Future<void> preCarregarTodosOsIcones() async {
    final tipos = ['assalto', 'tentativa', 'furto', 'outro'];

    await Future.wait(
      tipos.map((tipo) => criarMarkerPersonalizado(tipo: tipo)),
    );
  }
}
