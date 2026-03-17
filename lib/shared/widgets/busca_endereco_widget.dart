import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BuscaEnderecoWidget extends StatefulWidget {
  final Function(LatLng, String) onEnderecoSelecionado;

  const BuscaEnderecoWidget({super.key, required this.onEnderecoSelecionado});

  @override
  State<BuscaEnderecoWidget> createState() => _BuscaEnderecoWidgetState();
}

class _BuscaEnderecoWidgetState extends State<BuscaEnderecoWidget> {
  final _controller = TextEditingController();
  List<Location> _resultados = [];
  List<String> _enderecos = [];
  bool _buscando = false;
  bool _mostrarResultados = false;

  Future<void> _buscar(String texto) async {
    if (texto.trim().length < 3) {
      setState(() {
        _resultados = [];
        _enderecos = [];
        _mostrarResultados = false;
      });
      return;
    }

    setState(() => _buscando = true);

    try {
      final textoBusca = '$texto, Brasil';
      final locations = await locationFromAddress(textoBusca);
      final enderecos = await Future.wait(
        locations.take(5).map((loc) async {
          final placemarks = await placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final partes = [
              if (p.street != null && p.street!.isNotEmpty) p.street,
              if (p.subLocality != null && p.subLocality!.isNotEmpty)
                p.subLocality,
              if (p.locality != null && p.locality!.isNotEmpty) p.locality,
              if (p.administrativeArea != null &&
                  p.administrativeArea!.isNotEmpty)
                p.administrativeArea,
            ];
            return partes.join(', ');
          }
          return '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}';
        }),
      );

      if (!mounted) return;
      setState(() {
        _resultados = locations.take(5).toList();
        _enderecos = enderecos;
        _mostrarResultados = true;
        _buscando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _resultados = [];
        _enderecos = [];
        _mostrarResultados = false;
        _buscando = false;
      });

      if (_controller.text.trim().length >= 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Endereço não encontrado.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  void _selecionarResultado(int index) {
    final loc = _resultados[index];
    final endereco = _enderecos[index];
    _controller.text = endereco;
    setState(() => _mostrarResultados = false);
    widget.onEnderecoSelecionado(LatLng(loc.latitude, loc.longitude), endereco);
  }

  void _limpar() {
    _controller.clear();
    setState(() {
      _resultados = [];
      _enderecos = [];
      _mostrarResultados = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _controller,
            onChanged: _buscar,
            decoration: InputDecoration(
              hintText: 'Buscar endereço ou bairro...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: Colors.deepOrange),
              suffixIcon: _buscando
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.deepOrange,
                        ),
                      ),
                    )
                  : _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: _limpar,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
        if (_mostrarResultados && _enderecos.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _enderecos.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: Colors.deepOrange,
                    size: 20,
                  ),
                  title: Text(
                    _enderecos[index],
                    style: const TextStyle(fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => _selecionarResultado(index),
                );
              },
            ),
          ),
      ],
    );
  }
}
