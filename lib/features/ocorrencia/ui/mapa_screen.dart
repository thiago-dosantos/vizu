import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../data/dao/ocorrencia_dao.dart';
import '../model/ocorrencia_model.dart';
import '../../../core/utils/marker_utils.dart';
import 'cadastro_screen.dart';
import 'detalhe_screen.dart';
import '../../../shared/widgets/busca_endereco_widget.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  GoogleMapController? _mapController;
  final OcorrenciaDao _dao = OcorrenciaDao();

  static const LatLng _posicaoInicial = LatLng(-15.7801, -47.9292);

  Set<Marker> _markers = {};
  Heatmap? _heatmap;
  Position? _posicaoAtual;
  bool _carregando = true;
  bool _mostrarHeatmap = false;
  bool _mostrarMarkers = true;
  String? _filtroTipo;
  bool _mostrarBusca = false;

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  void _irParaEndereco(LatLng latLng) {
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    setState(() => _mostrarBusca = false);
  }

  Future<void> _inicializar() async {
    await _obterLocalizacao();
    await _carregarMarkers();
    await _carregarHeatmap();
    setState(() => _carregando = false);
  }

  Future<void> _obterLocalizacao() async {
    try {
      LocationPermission permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.deniedForever) {
        _mostrarErro('Permissão de localização negada permanentemente.');
        return;
      }
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() => _posicaoAtual = posicao);
    } catch (e) {
      _mostrarErro('Não foi possível obter a localização.');
    }
  }

  Future<void> _carregarMarkers() async {
    final ocorrencias = await _dao.buscarTodas();
    final futures = ocorrencias.map((o) => _criarMarker(o));
    final markers = await Future.wait(futures);
    setState(() => _markers = markers.toSet());
  }

  Future<Marker> _criarMarker(OcorrenciaModel ocorrencia) async {
    final icone = await MarkerUtils.criarMarkerPersonalizado(
      tipo: ocorrencia.tipo,
    );
    return Marker(
      markerId: MarkerId(ocorrencia.id.toString()),
      position: LatLng(ocorrencia.latitude, ocorrencia.longitude),
      infoWindow: InfoWindow(
        title: ocorrencia.titulo,
        snippet: ocorrencia.tipo,
      ),
      icon: icone,
      onTap: () => _abrirDetalhe(ocorrencia),
    );
  }

  Future<void> _carregarHeatmap() async {
    final ocorrencias = await _dao.buscarTodas();

    if (ocorrencias.isEmpty) {
      setState(() => _heatmap = null);
      return;
    }

    final pontos = ocorrencias.map((o) {
      final tipo = o.tipo.toLowerCase();
      double peso = 1.0;
      if (tipo == 'assalto') peso = 3.0;
      if (tipo == 'tentativa') peso = 2.0;
      if (tipo == 'furto') peso = 1.5;
      return WeightedLatLng(LatLng(o.latitude, o.longitude), weight: peso);
    }).toList();

    setState(() {
      _heatmap = Heatmap(
        heatmapId: const HeatmapId('ocorrencias_heatmap'),
        data: pontos,
        radius: HeatmapRadius.fromPixels(50),
        opacity: 0.8,
      );
    });
  }

  Set<Marker> get _markersFiltrados {
    if (_filtroTipo == null) return _markers;
    return _markers.where((m) {
      return m.infoWindow.snippet?.toLowerCase() == _filtroTipo!.toLowerCase();
    }).toSet();
  }

  void _abrirDetalhe(OcorrenciaModel ocorrencia) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalheScreen(ocorrencia: ocorrencia)),
    );
  }

  void _irParaLocalizacaoAtual() {
    if (_posicaoAtual == null || _mapController == null) return;
    _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(_posicaoAtual!.latitude, _posicaoAtual!.longitude),
        15,
      ),
    );
  }

  void _mostrarErro(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  Future<void> _abrirCadastro() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CadastroScreen()),
    );
    await _carregarMarkers();
    await _carregarHeatmap();
  }

  Color _corParaFiltro(String? tipo) {
    switch (tipo?.toLowerCase()) {
      case 'assalto':
        return Colors.red.shade900;
      case 'tentativa':
        return Colors.orange.shade800;
      case 'furto':
        return Colors.amber.shade900;
      case 'outro':
        return Colors.blueGrey;
      default:
        return Colors.deepOrange;
    }
  }

  Widget _buildFiltros() {
    final tipos = [null, 'Assalto', 'Tentativa', 'Furto', 'Outro'];

    return Positioned(
      top: 12,
      left: 12,
      right: 12,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tipos.map((tipo) {
            final selecionado = _filtroTipo == tipo;
            final cor = _corParaFiltro(tipo);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filtroTipo = tipo),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selecionado ? cor : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selecionado ? cor : Colors.grey.shade300,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    tipo ?? 'Todos',
                    style: TextStyle(
                      color: selecionado ? Colors.white : Colors.grey.shade700,
                      fontWeight: selecionado
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posicaoMapa = _posicaoAtual != null
        ? LatLng(_posicaoAtual!.latitude, _posicaoAtual!.longitude)
        : _posicaoInicial;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vizu'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar marcadores',
            onPressed: () async {
              await _carregarMarkers();
              await _carregarHeatmap();
            },
          ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: posicaoMapa,
                    zoom: 14,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  markers: _mostrarMarkers ? _markersFiltrados : {},
                  heatmaps: _heatmap != null && _mostrarHeatmap
                      ? {_heatmap!}
                      : {},
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),

                _buildFiltros(),

                if (_mostrarBusca)
                  Positioned(
                    top: 60,
                    left: 12,
                    right: 12,
                    child: BuscaEnderecoWidget(
                      onEnderecoSelecionado: (latLng, _) =>
                          _irParaEndereco(latLng),
                    ),
                  ),

                Positioned(
                  right: 12,
                  bottom: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Busca
                      FloatingActionButton.small(
                        heroTag: 'busca',
                        onPressed: () =>
                            setState(() => _mostrarBusca = !_mostrarBusca),
                        backgroundColor: _mostrarBusca
                            ? Colors.deepOrange
                            : Colors.white,
                        tooltip: 'Buscar endereço',
                        child: Icon(
                          Icons.search,
                          color: _mostrarBusca
                              ? Colors.white
                              : Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Heatmap
                      FloatingActionButton.small(
                        heroTag: 'heatmap',
                        onPressed: () =>
                            setState(() => _mostrarHeatmap = !_mostrarHeatmap),
                        backgroundColor: _mostrarHeatmap
                            ? Colors.deepOrange
                            : Colors.white,
                        tooltip: 'Alternar Heatmap',
                        child: Icon(
                          Icons.whatshot,
                          color: _mostrarHeatmap
                              ? Colors.white
                              : Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Markers
                      FloatingActionButton.small(
                        heroTag: 'markers',
                        onPressed: () =>
                            setState(() => _mostrarMarkers = !_mostrarMarkers),
                        backgroundColor: _mostrarMarkers
                            ? Colors.deepOrange
                            : Colors.white,
                        tooltip: 'Alternar Marcadores',
                        child: Icon(
                          Icons.location_on,
                          color: _mostrarMarkers
                              ? Colors.white
                              : Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Localização atual
                      FloatingActionButton.small(
                        heroTag: 'localizacao',
                        onPressed: _irParaLocalizacaoAtual,
                        backgroundColor: Colors.white,
                        tooltip: 'Minha localização',
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Registrar
                      FloatingActionButton.extended(
                        heroTag: 'nova',
                        onPressed: _abrirCadastro,
                        backgroundColor: Colors.deepOrange,
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text(
                          'Registrar',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
