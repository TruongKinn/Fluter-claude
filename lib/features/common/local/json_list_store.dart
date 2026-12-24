import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'sync_merge.dart';

/// A list of JSON objects kept on the device and, when signed in, on Supabase.
class JsonListStore {
  const JsonListStore(this.key);

  final String key;

  static const _table = 'user_data';

  /// Null when signed out, or in a background isolate without Supabase.
  SupabaseClient? get _client {
    try {
      final client = Supabase.instance.client;
      return client.auth.currentUser == null ? null : client;
    } catch (_) {
      return null;
    }
  }

  Future<JsonList> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    final local =
        raw == null ? <Map<String, dynamic>>[] : _decode(jsonDecode(raw));
    final client = _client;
    if (client == null) return local;

    final userId = client.auth.currentUser!.id;
    try {
      final row = await client
          .from(_table)
          .select()
          .eq('user_id', userId)
          .eq('key', key)
          .maybeSingle();
      final merged = mergeLists(
        local: local,
        localUpdated: prefs.getInt('${key}_updated') ?? 0,
        owner: prefs.getString('${key}_owner'),
        userId: userId,
        remote: row == null ? null : _decode(row['value']),
        remoteUpdated: row == null
            ? 0
            : DateTime.parse(row['updated_at'] as String)
                .millisecondsSinceEpoch,
      );
      await write(merged);
      return merged;
    } catch (e) {
      debugPrint('[JsonListStore.read] $key: $e');
      return local;
    }
  }

  Future<void> write(JsonList items) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();
    await prefs.setString(key, jsonEncode(items));
    await prefs.setInt('${key}_updated', now.millisecondsSinceEpoch);
    final client = _client;
    if (client == null) return;

    final userId = client.auth.currentUser!.id;
    try {
      await client.from(_table).upsert({
        'user_id': userId,
        'key': key,
        'value': items,
        'updated_at': now.toIso8601String(),
      });
      await prefs.setString('${key}_owner', userId);
    } catch (e) {
      // Offline: the newer local copy is sent on the next sync.
      debugPrint('[JsonListStore.write] $key: $e');
    }
  }

  JsonList _decode(dynamic value) =>
      [for (final item in value as List) Map<String, dynamic>.from(item)];
}
