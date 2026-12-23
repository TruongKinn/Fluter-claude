import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A small list of JSON objects persisted on the device.
class JsonListStore {
  const JsonListStore(this.key);

  final String key;

  Future<List<Map<String, dynamic>>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> write(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }
}
