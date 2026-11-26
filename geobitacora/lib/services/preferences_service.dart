import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/field_evidence.dart';

class PreferencesService {
  static const String _inspectorKey = 'inspector_name';
  static const String _evidencesKey = 'saved_evidences';

  Future<void> saveInspectorName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_inspectorKey, name.trim());
  }

  Future<String> getInspectorName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_inspectorKey) ?? 'Inspector de Campo';
  }

  Future<void> saveEvidences(List<FieldEvidence> evidences) async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList =
        evidences.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_evidencesKey, encodedList);
  }

  Future<List<FieldEvidence>> getEvidences() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedList = prefs.getStringList(_evidencesKey) ?? [];
    return encodedList
        .map((item) =>
            FieldEvidence.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }
}