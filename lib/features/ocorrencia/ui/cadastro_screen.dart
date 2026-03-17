import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl/intl.dart';
import '../data/dao/ocorrencia_dao.dart';
import '../model/ocorrencia_model.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final OcorrenciaDao _dao = OcorrenciaDao();

  String _tipoSelecionado = 'Assalto';
  DateTime _dataSelecionada = DateTime.now();
  LatLng? _localizacaoSelecionada;
  bool _salvando = false;

  final List<String> _tipos = ['Assalto', 'Tentativa', 'Furto', 'Outro'];

  @override
  void initState() {
    super.initState();
    _obterLocalizacaoAtual();
  }

  Future<void> _obterLocalizacaoAtual() async {
    try {
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _localizacaoSelecionada = LatLng(posicao.latitude, posicao.longitude);
      });
    } catch (_) {}
  }

  Future<void> _selecionarData() async {
    final hoje = DateTime.now();
    final selecionada = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(hoje.year - 1),
      lastDate: hoje,
      locale: const Locale('pt', 'BR'),
    );
    if (selecionada != null) {
      setState(() => _dataSelecionada = selecionada);
    }
  }

  Future<void> _selecionarLocalizacaoNoMapa() async {
    if (_localizacaoSelecionada == null) return;

    final resultado = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => _SeletorLocalizacaoScreen(
          localizacaoInicial: _localizacaoSelecionada!,
        ),
      ),
    );

    if (resultado != null) {
      setState(() => _localizacaoSelecionada = resultado);
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_localizacaoSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aguarde a localização ser carregada.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _salvando = true);

    final ocorrencia = OcorrenciaModel(
      titulo: _tituloController.text.trim(),
      descricao: _descricaoController.text.trim(),
      tipo: _tipoSelecionado,
      latitude: _localizacaoSelecionada!.latitude,
      longitude: _localizacaoSelecionada!.longitude,
      dataOcorrencia: DateFormat('yyyy-MM-dd').format(_dataSelecionada),
      criadoEm: DateTime.now().toIso8601String(),
    );

    await _dao.inserir(ocorrencia);

    setState(() => _salvando = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ocorrencia Registrada com Sucesso!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Ocorrência'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título *',
                  hintText: 'Digite um Titulo para a Ocorrência',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Informe um título' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição *',
                  hintText: 'Descreva o que aconteceu...',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Informa uma descrião'
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField2<String>(
                value: _tipoSelecionado,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Ocorrência *',
                  prefixIcon: Icon(Icons.warning_amber),
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                ),
                buttonStyleData: const ButtonStyleData(
                  padding: EdgeInsets.only(right: 8),
                ),
                iconStyleData: const IconStyleData(
                  icon: Icon(Icons.arrow_drop_down, color: Colors.deepOrange),
                ),
                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                menuItemStyleData: const MenuItemStyleData(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                ),
                items: _tipos.map((tipo) {
                  return DropdownMenuItem(value: tipo, child: Text(tipo));
                }).toList(),
                validator: (v) =>
                    v == null ? 'Selecione um tipo de ocorrência' : null,
                onChanged: (v) => setState(() => _tipoSelecionado = v!),
              ),
              const SizedBox(height: 16),

              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: const BorderSide(color: Colors.grey),
                ),
                leading: const Icon(
                  Icons.calendar_today,
                  color: Colors.deepOrange,
                ),
                title: const Text('Data da Ocorrência'),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy').format(_dataSelecionada),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: _selecionarData,
              ),
              const SizedBox(height: 16),

              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: const BorderSide(color: Colors.grey),
                ),
                leading: const Icon(
                  Icons.calendar_today,
                  color: Colors.deepOrange,
                ),
                title: const Text('Localização'),
                subtitle: _localizacaoSelecionada == null
                    ? const Text('Obtendo Localização...')
                    : Text(
                        'Lat: ${_localizacaoSelecionada!.latitude.toStringAsFixed(5)}\n'
                        'Lng: ${_localizacaoSelecionada!.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                trailing: const Icon(Icons.map, color: Colors.deepOrange),
                onTap: _selecionarLocalizacaoNoMapa,
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(8),
                    ),
                  ),
                  icon: _salvando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _salvando ? 'Salvando....' : 'Registrar Ocorrência',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeletorLocalizacaoScreen extends StatefulWidget {
  final LatLng localizacaoInicial;

  const _SeletorLocalizacaoScreen({required this.localizacaoInicial});

  @override
  State<_SeletorLocalizacaoScreen> createState() =>
      _SeletorLocalizacaoScreenState();
}

class _SeletorLocalizacaoScreenState extends State<_SeletorLocalizacaoScreen> {
  late LatLng _posicaoSelecionada;

  @override
  void initState() {
    super.initState();
    _posicaoSelecionada = widget.localizacaoInicial;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecione o local'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _posicaoSelecionada),
            child: const Text(
              'Confirmar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.localizacaoInicial,
              zoom: 16,
            ),
            onTap: (latLng) => setState(() => _posicaoSelecionada = latLng),
            markers: {
              Marker(
                markerId: const MarkerId('selecionado'),
                position: _posicaoSelecionada,
              ),
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Toque no mapa para marcar o local exato',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
