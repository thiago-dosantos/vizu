import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../model/ocorrencia_model.dart';
import '../data/dao/ocorrencia_dao.dart';

class DetalheScreen extends StatelessWidget {
  final OcorrenciaModel ocorrencia;

  const DetalheScreen({super.key, required this.ocorrencia});

  Color _corParaTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'assalto':
        return Colors.red;
      case 'tentativa':
        return Colors.orange;
      case 'furto':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData _iconParaTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'assalto':
        return Icons.warning_rounded;
      case 'tentativa':
        return Icons.warning_amber_rounded;
      case 'furto':
        return Icons.remove_shopping_cart;
      default:
        return Icons.help_outline;
    }
  }

  String _formatarData(String data) {
    try {
      final parsed = DateTime.parse(data);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return data;
    }
  }

  Future<void> _confirmarExclusao(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir ocorrência'),
        content: const Text('Tem certeza que deseja excluir este registro'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await OcorrenciaDao().deletar(ocorrencia.id!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ocorrência Excluída!'),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cor = _corParaTipo(ocorrencia.tipo);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Excluir Ocorrência',
            onPressed: () => _confirmarExclusao(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(ocorrencia.latitude, ocorrencia.longitude),
                  zoom: 16,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('detalhe'),
                    position: LatLng(ocorrencia.latitude, ocorrencia.longitude),
                  ),
                },
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
                scrollGesturesEnabled: false,
                zoomGesturesEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: cor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconParaTipo(ocorrencia.tipo),
                          color: cor,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          ocorrencia.tipo.toUpperCase(),
                          style: TextStyle(
                            color: cor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    ocorrencia.titulo,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Divider(),

                  _InfoTile(
                    icone: Icons.description_outlined,
                    label: 'Descrição',
                    valor: ocorrencia.descricao,
                  ),
                  const Divider(),

                  _InfoTile(
                    icone: Icons.calendar_today_outlined,
                    label: 'Data da Ocorrência',
                    valor: _formatarData(ocorrencia.dataOcorrencia),
                  ),
                  const Divider(),

                  _InfoTile(
                    icone: Icons.access_time_outlined,
                    label: 'Registrado em: ',
                    valor: _formatarData(ocorrencia.criadoEm),
                  ),
                  const Divider(),

                  _InfoTile(
                    icone: Icons.location_on_outlined,
                    label: 'Coordenadas',
                    valor:
                        'Lat: ${ocorrencia.latitude.toStringAsFixed(6)}\n'
                        'Lat: ${ocorrencia.longitude.toStringAsFixed(6)}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icone;
  final String label;
  final String valor;

  const _InfoTile({
    required this.icone,
    required this.label,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: Colors.deepOrange, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(valor, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
