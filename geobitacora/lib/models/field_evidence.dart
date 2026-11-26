import 'dart:convert';
import 'dart:typed_data';

class FieldEvidence {
  const FieldEvidence({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.isUrgent,
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    required this.imageBytes,
    this.weatherSummary = 'Clima no disponible',
    this.weatherRecommendation = 'Sin recomendaciones climáticas adicionales.',
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final bool isUrgent;
  final double latitude;
  final double longitude;
  final DateTime capturedAt;
  final Uint8List imageBytes;
  final String weatherSummary;
  final String weatherRecommendation;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'isUrgent': isUrgent,
      'latitude': latitude,
      'longitude': longitude,
      'capturedAt': capturedAt.toIso8601String(),
      'imageBase64': base64Encode(imageBytes),
      'weatherSummary': weatherSummary,
      'weatherRecommendation': weatherRecommendation,
    };
  }

  factory FieldEvidence.fromJson(Map<String, dynamic> json) {
    return FieldEvidence(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      isUrgent: json['isUrgent'] as bool,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      imageBytes: base64Decode(json['imageBase64'] as String),
      weatherSummary: (json['weatherSummary'] as String?) ?? 'Clima no disponible',
      weatherRecommendation: (json['weatherRecommendation'] as String?) ??
          'Sin recomendaciones climáticas adicionales.',
    );
  }
}