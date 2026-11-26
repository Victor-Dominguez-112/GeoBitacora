import 'package:flutter/material.dart';
import '../models/field_evidence.dart';

class EvidenceDetailsCard extends StatelessWidget {
  const EvidenceDetailsCard({super.key, required this.evidence});

  final FieldEvidence evidence;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} - $hour:$minute hrs';
  }

  String _toDMS(double value, {required bool isLatitude}) {
    final direction = isLatitude
        ? (value >= 0 ? 'N' : 'S')
        : (value >= 0 ? 'E' : 'W');
    final absVal = value.abs();
    final degrees = absVal.floor();
    final minutesFull = (absVal - degrees) * 60;
    final minutes = minutesFull.floor();
    final seconds = (minutesFull - minutes) * 60;

    final minStr = minutes.toString().padLeft(2, '0');
    final secStr = seconds.toStringAsFixed(1).padLeft(4, '0');
    return '$degrees°$minStr\'$secStr"$direction';
  }

  String _formatFullCoordinates(double lat, double lng) {
    return '${_toDMS(lat, isLatitude: true)} ${_toDMS(lng, isLatitude: false)}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(evidence.category),
                  avatar: const Icon(Icons.folder_outlined, size: 18),
                ),
                if (evidence.isUrgent)
                  const Chip(
                    label: Text(
                      'URGENTE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: Colors.redAccent,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              evidence.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              evidence.description,
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            const Divider(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: Colors.teal, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Decimal: ${evidence.latitude.toStringAsFixed(6)}, ${evidence.longitude.toStringAsFixed(6)}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Coordenada DMS: ${_formatFullCoordinates(evidence.latitude, evidence.longitude)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.teal.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.teal, size: 20),
                const SizedBox(width: 8),
                Text(_formatDate(evidence.capturedAt)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.wb_sunny_outlined,
                  color: Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    evidence.weatherSummary,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.teal.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.engineering, color: Colors.teal, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Diagnóstico y recomendación:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    evidence.weatherRecommendation,
                    style: const TextStyle(fontSize: 14),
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