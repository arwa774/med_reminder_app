import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../models/medication.dart';

class LocalStorageService {
  static const String _medsKey = 'cached_medications';
  static const String _langKey = 'app_language';

  // Sauvegarder les médicaments localement
  static Future<void> saveMedications(List<Medication> medications) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = medications.map((m) => jsonEncode(m.toMap())).toList();
    await prefs.setStringList(_medsKey, jsonList);
  }

  // Récupérer les médicaments localement
  static Future<List<Medication>> getMedications() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_medsKey) ?? [];
    return jsonList
        .map((json) => Medication.fromMap(jsonDecode(json)))
        .toList();
  }

  // Sauvegarder la langue
  static Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, lang);
  }

  // Récupérer la langue
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_langKey) ?? 'fr';
  }

  // Vider le cache
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}