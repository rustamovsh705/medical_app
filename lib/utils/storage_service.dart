import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:medical_app/models/medication.dart';

class StorageService {
  static const String _keyHeight = 'user_height';
  static const String _keyWeight = 'user_weight';
  static const String _keyLocale = 'selected_locale';

  static Future<void> saveUserData(double height, double weight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyHeight, height);
    await prefs.setDouble(_keyWeight, weight);
  }

  static Future<Map<String, double?>> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'height': prefs.getDouble(_keyHeight),
      'weight': prefs.getDouble(_keyWeight),
    };
  }

  static Future<void> saveLocale(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocale, languageCode);
  }

  static Future<String?> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLocale);
  }

  static const String _keyMedications = 'medications';

  static Future<void> saveMedications(List<Medication> medications) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonData = medications.map((m) => json.encode(m.toJson())).toList();
    await prefs.setStringList(_keyMedications, jsonData);
  }

  static Future<List<Medication>> loadMedications() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonData = prefs.getStringList(_keyMedications);
    if (jsonData == null) return [];
    return jsonData.map((item) => Medication.fromJson(json.decode(item))).toList();
  }
}
