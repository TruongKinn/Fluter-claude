import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/local/json_list_store.dart';
import '../model/monitor_record.dart';
import '../model/monitor_target.dart';

class MonitorRepository {
  MonitorRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              validateStatus: (_) => true,
            ));

  final Dio _dio;
  static const _store = JsonListStore('monitor_targets_key');

  Future<List<MonitorTarget>> load() async =>
      (await _store.read()).map(MonitorTarget.fromJson).toList();

  Future<void> save(List<MonitorTarget> targets) =>
      _store.write([for (final t in targets) t.toJson()]);

  static const _secure = FlutterSecureStorage();
  static const _tokenKey = 'github_token';

  Future<String?> readToken() => _secure.read(key: _tokenKey);

  /// An empty value removes the token.
  Future<void> saveToken(String token) => token.isEmpty
      ? _secure.delete(key: _tokenKey)
      : _secure.write(key: _tokenKey, value: token);

  // One key per target, so checks running in parallel do not overwrite
  // each other.
  static String _recordKey(String id) => 'monitor_record_$id';

  Future<MonitorRecord> loadRecord(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recordKey(id));
    return raw == null
        ? const MonitorRecord()
        : MonitorRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<MonitorRecord> record(String id, MonitorCheck check) async {
    final next = (await loadRecord(id)).apply(check);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_recordKey(id), jsonEncode(next.toJson()));
    return next;
  }

  Future<void> removeRecord(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recordKey(id));
  }

  /// Picks up what the background task wrote since the app last looked.
  Future<void> reload() async =>
      (await SharedPreferences.getInstance()).reload();

  Future<MonitorCheck> check(MonitorTarget target) async {
    try {
      if (target.type == MonitorType.website) {
        final response = await _dio.get<dynamic>(target.address);
        final code = response.statusCode ?? 0;
        return MonitorCheck(code >= 200 && code < 400
            ? MonitorStatus.up
            : MonitorStatus.down);
      }
      final token = await readToken();
      final response = await _dio.get<dynamic>(
        'https://api.github.com/repos/${target.address}/actions/runs',
        queryParameters: {'per_page': monitorHistoryLength},
        // The token goes to api.github.com only, never to watched websites.
        options: Options(
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      // Private or missing repos and rate limits are not build failures.
      if (response.statusCode != 200) {
        return const MonitorCheck(MonitorStatus.unknown);
      }
      return MonitorCheck.fromRuns(response.data as Map<String, dynamic>);
    } on DioException {
      return MonitorCheck(target.type == MonitorType.website
          ? MonitorStatus.down
          : MonitorStatus.unknown);
    }
  }
}
