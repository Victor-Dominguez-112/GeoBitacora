import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  Future<Map<String, dynamic>> fetchRawWeather(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&current_weather=true',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final current = data['current_weather'] as Map<String, dynamic>;
        return {
          'temp': (current['temperature'] as num).toDouble(),
          'code': (current['weathercode'] as num).toInt(),
        };
      }
    } catch (_) {
      // Si no hay conexión, devuelve nulos para usar respaldo local
    }
    return {'temp': null, 'code': null};
  }

  String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
  }

  Map<String, String> buildCrossAnalysis({
    required String title,
    required String description,
    required String category,
    required double? temp,
    required int? weatherCode,
  }) {
    final fullText = _normalize('$title $description');

    final bool hasWeather = temp != null && weatherCode != null;
    final bool isRainy = hasWeather &&
        ((weatherCode >= 51 && weatherCode <= 67) ||
            (weatherCode >= 80 && weatherCode <= 82) ||
            (weatherCode >= 95 && weatherCode <= 99));
    final bool isFoggy = hasWeather && (weatherCode == 45 || weatherCode == 48);
    final bool isHot = hasWeather && temp >= 28.0;

    final String summary;
    if (!hasWeather) {
      summary = 'Sin conexión a API climática';
    } else if (isRainy) {
      summary = '${temp.toStringAsFixed(1)}°C • Lluvioso / Húmedo';
    } else if (isFoggy) {
      summary = '${temp.toStringAsFixed(1)}°C • Neblina / Humedad alta';
    } else if (isHot) {
      summary = '${temp.toStringAsFixed(1)}°C • Caluroso / Seco';
    } else {
      summary = '${temp.toStringAsFixed(1)}°C • Despejado / Templado';
    }

    // 1. Escenario: Inundación / encharcamiento / agua estancada
    if (fullText.contains('inunda') ||
        fullText.contains('charco') ||
        fullText.contains('agua estancada') ||
        fullText.contains('anega')) {
      if (isRainy) {
        return {
          'summary': summary,
          'recommendation':
              'Inundación asociada a lluvia activa: verificar obstrucción de coladeras pluviales, acordonar zona y programar desazolve inmediato.',
        };
      }
      return {
        'summary': summary,
        'recommendation':
            'Inundación detectada en clima sin lluvia: se descarta origen pluvial. Probable fuga en red de agua potable o colapso de drenaje; requiere cuadrilla hidráulica urgente.',
      };
    }

    // 2. Escenario: Poste / madera / estructura
    if (fullText.contains('poste') || fullText.contains('madera')) {
      if (isRainy || isFoggy) {
        return {
          'summary': summary,
          'recommendation':
              'Zona húmeda/lluviosa detectada: evitar sustitución con madera por riesgo de pudrición; instalar poste de concreto armado o acero galvanizado.',
        };
      }
      return {
        'summary': summary,
        'recommendation':
            'Clima seco/cálido detectado: reemplazar estructura dañada por concreto hidráulico o material con protección UV y antitermitas.',
      };
    }

    // 3. Escenario: Cableado / luminaria / falla eléctrica
    if (fullText.contains('cable') ||
        fullText.contains('luz') ||
        fullText.contains('luminaria') ||
        fullText.contains('transformador') ||
        fullText.contains('electric')) {
      if (isRainy || isFoggy) {
        return {
          'summary': summary,
          'recommendation':
              'Riesgo eléctrico elevado por humedad ambiental: aislar el perímetro de inmediato y usar equipo dieléctrico antes de intervenir.',
        };
      }
      return {
        'summary': summary,
        'recommendation':
            'Temperatura elevada detectada: revisar sobrecalentamiento en transformadores, sulfatación de conexiones o dilatación térmica en líneas.',
      };
    }

    // 4. Escenario: Bache / pavimento / asfalto
    if (fullText.contains('bache') ||
        fullText.contains('pavimento') ||
        fullText.contains('asfalto') ||
        fullText.contains('hundimiento')) {
      if (isRainy || isFoggy) {
        return {
          'summary': summary,
          'recommendation':
              'Superficie húmeda detectada: aplicar mezcla asfáltica en frío provisional y programar bacheo definitivo en seco para evitar desprendimiento.',
        };
      }
      return {
        'summary': summary,
        'recommendation':
            'Condiciones secas óptimas: proceder con bacheo asfáltico en caliente o reposición de losa de concreto hidráulico.',
      };
    }

    // 5. Escenario: Fuga / tubería / drenaje
    if (fullText.contains('fuga') ||
        fullText.contains('tuberia') ||
        fullText.contains('drenaje') ||
        fullText.contains('alcantarilla')) {
      return {
        'summary': summary,
        'recommendation': isHot
            ? 'Fuga/drenaje expuesto a calor ($summary): riesgo sanitario elevado por evaporación y malos olores; priorizar sellado hidráulico.'
            : 'Fuga o daño hidráulico reportado ($summary): cerrar válvula de seccionamiento cercana y sustituir tramo afectado.',
      };
    }

    // 6. Respaldo general según categoría y clima
    if (isRainy || isFoggy) {
      return {
        'summary': summary,
        'recommendation':
            'Condición húmeda en sitio ($category): utilizar materiales impermeables, selladores anticorrosivos o concreto de fraguado rápido.',
      };
    }

    if (isHot) {
      return {
        'summary': summary,
        'recommendation':
            'Alta radiación/temperatura ($category): considerar dilatación térmica de materiales y curado húmedo si se trabaja con concreto.',
      };
    }

    return {
      'summary': summary,
      'recommendation':
          'Condiciones climáticas estables para intervención en $category; seguir protocolo estándar de mantenimiento.',
    };
  }
}