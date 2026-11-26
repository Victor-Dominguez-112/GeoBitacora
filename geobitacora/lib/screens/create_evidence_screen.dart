import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/field_evidence.dart';
import '../providers/evidence_provider.dart';
import '../services/api_service.dart';
import '../services/camera_service.dart';
import '../services/location_service.dart';
import '../widgets/capture_button.dart';

class CreateEvidenceScreen extends StatefulWidget {
  const CreateEvidenceScreen({super.key});

  @override
  State<CreateEvidenceScreen> createState() => _CreateEvidenceScreenState();
}

class _CreateEvidenceScreenState extends State<CreateEvidenceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  final LocationService _locationService = LocationService();
  final CameraService _cameraService = CameraService();
  final ApiService _apiService = ApiService();

  final List<String> _categories = [
    'Infraestructura',
    'Seguridad',
    'Servicios',
    'Otro',
  ];
  String _selectedCategory = 'Infraestructura';
  bool _isUrgent = false;
  bool _isCapturing = false;

  Uint8List? _imageBytes;
  double? _latitude;
  double? _longitude;
  DateTime? _capturedAt;
  double? _rawTemp;
  int? _rawWeatherCode;
  String? _weatherSummary;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _closeKeyboard() {
    FocusScope.of(context).unfocus();
  }

  Future<void> _captureEvidence() async {
    _closeKeyboard();
    setState(() => _isCapturing = true);
    try {
      final position = await _locationService.getCurrentLocation();
      final rawWeather = await _apiService.fetchRawWeather(
        position.latitude,
        position.longitude,
      );
      final bytes = await _cameraService.takePhotoBytes();

      if (bytes != null && mounted) {
        final temp = rawWeather['temp'] as double?;
        final code = rawWeather['code'] as int?;
        final preview = _apiService.buildCrossAnalysis(
          title: _titleController.text,
          description: _descController.text,
          category: _selectedCategory,
          temp: temp,
          weatherCode: code,
        );

        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _rawTemp = temp;
          _rawWeatherCode = code;
          _weatherSummary = preview['summary'];
          _imageBytes = bytes;
          _capturedAt = DateTime.now();
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _saveReport() async {
    _closeKeyboard();
    if (!_formKey.currentState!.validate()) return;

    if (_imageBytes == null || _latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Primero captura la ubicación GPS y la fotografía.'),
        ),
      );
      return;
    }

    // Ejecuta el análisis cruzado final con el texto completo del reporte
    final finalAnalysis = _apiService.buildCrossAnalysis(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      temp: _rawTemp,
      weatherCode: _rawWeatherCode,
    );

    final newEvidence = FieldEvidence(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      isUrgent: _isUrgent,
      latitude: _latitude!,
      longitude: _longitude!,
      capturedAt: _capturedAt ?? DateTime.now(),
      imageBytes: _imageBytes!,
      weatherSummary: finalAnalysis['summary']!,
      weatherRecommendation: finalAnalysis['recommendation']!,
    );

    await context.read<EvidenceProvider>().addEvidence(newEvidence);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final liveAnalysis = (_imageBytes != null)
        ? _apiService.buildCrossAnalysis(
            title: _titleController.text,
            description: _descController.text,
            category: _selectedCategory,
            temp: _rawTemp,
            weatherCode: _rawWeatherCode,
          )
        : null;

    return GestureDetector(
      onTap: _closeKeyboard,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Registrar Evidencia'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_imageBytes != null) setState(() {});
                    },
                    decoration: const InputDecoration(
                      labelText: 'Título del reporte',
                      hintText: 'Ej. Calle inundada o poste dañado',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El título es obligatorio';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_imageBytes != null) setState(() {});
                    },
                    onFieldSubmitted: (_) => _closeKeyboard(),
                    decoration: const InputDecoration(
                      labelText: 'Descripción / Observaciones',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Agrega una breve descripción';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Categoría:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () {
                          _closeKeyboard();
                          setState(() => _selectedCategory = cat);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.teal : Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Marcar como reporte urgente'),
                    value: _isUrgent,
                    onChanged: (val) {
                      _closeKeyboard();
                      setState(() => _isUrgent = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  CaptureButton(
                    isLoading: _isCapturing,
                    onPressed: _captureEvidence,
                  ),
                  const SizedBox(height: 16),
                  if (_imageBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _imageBytes!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'GPS: ${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                      style: const TextStyle(
                        color: Colors.teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_weatherSummary != null && liveAnalysis != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Clima API: $_weatherSummary',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              liveAnalysis['recommendation'] ?? '',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: _saveReport,
                icon: const Icon(Icons.save),
                label: const Text(
                  'Guardar en Bitácora',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}