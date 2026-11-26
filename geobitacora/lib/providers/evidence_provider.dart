import 'package:flutter/foundation.dart';
import '../models/field_evidence.dart';
import '../services/preferences_service.dart';

class EvidenceProvider extends ChangeNotifier {
  final PreferencesService _prefsService = PreferencesService();
  final List<FieldEvidence> _evidences = [];

  List<FieldEvidence> get evidences => List.unmodifiable(_evidences);

  int get urgentCount => _evidences.where((e) => e.isUrgent).length;

  Future<void> loadEvidences() async {
    final saved = await _prefsService.getEvidences();
    _evidences
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  Future<void> addEvidence(FieldEvidence evidence) async {
    _evidences.insert(0, evidence);
    notifyListeners();
    await _prefsService.saveEvidences(_evidences);
  }

  Future<void> deleteEvidence(String id) async {
    _evidences.removeWhere((item) => item.id == id);
    notifyListeners();
    await _prefsService.saveEvidences(_evidences);
  }
}