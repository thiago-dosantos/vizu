import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../ocorrencia/data/dao/ocorrencia_dao.dart';
import '../../ocorrencia/model/ocorrencia_model.dart';
import '../../ocorrencia/ui/detalhe_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final OcorrenciaDao _dao = OcorrenciaDao();
  List<OcorrenciaModel> _ocorrencias = [];
  bool _carregando = true;
  String? _filtroTipo;

  @override
  void initState() {
    super.initState();
    _carregarOcorrencias();
  }

  Future<void> _carregarOcorrencias() async {
    setState(() => _carregando = true);
    final ocorrencias = await _dao.buscarTodas();
    setState(() {
      _ocorrencias = ocorrencias;
      _carregando = false;
    });
  }

  List<OcorrenciaModel> get _ocorrenciasFiltradas {
    if (_filtroTipo == null) return _ocorrencias;
    return _ocorrencias
        .where((o) => o.tipo.toLowerCase() == _filtroTipo!.toLowerCase())
        .toList();
  }

  String _formatarData(String data) {
    try {
      final parsed = DateTime.parse(data);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return data;
    }
  }

  Color _corParaTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'assalto':
        return Colors.red.shade900;
      case 'tentativa':
        return Colors.orange.shade800;
      case 'furto':
        return Colors.amber.shade900;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _iconeParaTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'assalto':
        return FontAwesomeIcons.gun;
      case 'tentativa':
        return FontAwesomeIcons.hand;
      case 'furto':
        return FontAwesomeIcons.mask;
      default:
        return FontAwesomeIcons.circleExclamation;
    }
  }

  void _abrirDetalhe(OcorrenciaModel ocorrencia) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalheScreen(ocorrencia: ocorrencia)),
    );
    await _carregarOcorrencias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed de Relatos'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: _carregarOcorrencias,
          ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _buildFiltros(),
          Expanded(
            child: _ocorrenciasFiltradas.isEmpty
                ? _buildVazio()
                : RefreshIndicator(
              onRefresh: _carregarOcorrencias,
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: _ocorrenciasFiltradas.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  return _buildCard(_ocorrenciasFiltradas[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltros() {
    final tipos = [null, 'Assalto', 'Tentativa', 'Furto', 'Outro'];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tipos.map((tipo) {
            final selecionado = _filtroTipo == tipo;
            final cor = tipo == null ? Colors.deepOrange : _corParaTipo(tipo);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(tipo ?? 'Todos'),
                selected: selecionado,
                onSelected: (_) => setState(() => _filtroTipo = tipo),
                selectedColor: cor.withOpacity(0.2),
                checkmarkColor: cor,
                labelStyle: TextStyle(
                  color: selecionado ? cor : Colors.grey.shade600,
                  fontWeight:
                  selecionado ? FontWeight.bold : FontWeight.normal,
                ),
                side: BorderSide(
                  color: selecionado ? cor : Colors.grey.shade300,
                ),
                backgroundColor: Colors.white,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildVazio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.feed_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Nenhum relato ainda.',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registre uma ocorrência pelo mapa.',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(OcorrenciaModel ocorrencia) {
    final cor = _corParaTipo(ocorrencia.tipo);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _abrirDetalhe(ocorrencia),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_iconeParaTipo(ocorrencia.tipo), color: cor),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ocorrencia.titulo,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: cor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: cor.withOpacity(0.4)),
                          ),
                          child: Text(
                            ocorrencia.tipo,
                            style: TextStyle(
                              color: cor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Text(
                      ocorrencia.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.access_time_outlined,
                          size: 12,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Registrado em ${_formatarData(ocorrencia.criadoEm)}',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade300),
            ],
          ),
        ),
      ),
    );
  }
}
