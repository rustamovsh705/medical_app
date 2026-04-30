import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mediapp/models/medication.dart';

class StorageService {
  static const String _medicationsKey = 'medications_list';

  static Future<void> saveMedications(List<Medication> medications) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      medications.map((m) => m.toJson()).toList(),
    );
    await prefs.setString(_medicationsKey, encodedData);
  }

  static Future<List<Medication>> loadMedications() async {
    final prefs = await SharedPreferences.getInstance();
    final String? medicationsString = prefs.getString(_medicationsKey);
    
    if (medicationsString != null) {
      final List<dynamic> decodedData = jsonDecode(medicationsString);
      return decodedData.map((item) => Medication.fromJson(item)).toList();
    }
    
    // Return empty list if no data is found
    return [];
  }

  static Future<void> saveUserData(double height, double weight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_height', height);
    await prefs.setDouble('user_weight', weight);
  }

  static Future<Map<String, double>> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final double height = prefs.getDouble('user_height') ?? 170.0; // default
    final double weight = prefs.getDouble('user_weight') ?? 70.0;  // default
    return {'height': height, 'weight': weight};
  }
}
