import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/local/json_list_store.dart';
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

  static const _statusKey = 'monitor_status_key';

  Future<Map<String, String>> loadStatuses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return Map<String, String>.from(
        jsonDecode(prefs.getString(_statusKey) ?? '{}') as Map);
  }

  Future<void> saveStatus(String id, MonitorStatus status) async {
    // A failed lookup says nothing, so the last known result is kept.
    if (status == MonitorStatus.unknown) return;
    final statuses = await loadStatuses();
    statuses[id] = status.name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_statusKey, jsonEncode(statuses));
  }

  Future<MonitorStatus> check(MonitorTarget target) async {
    try {
      if (target.type == MonitorType.website) {
        final response = await _dio.get<dynamic>(target.address);
        final code = response.statusCode ?? 0;
        return code >= 200 && code < 400
            ? MonitorStatus.up
            : MonitorStatus.down;
      }
      final token = await readToken();
      final response = await _dio.get<dynamic>(
        'https://api.github.com/repos/${target.address}/actions/runs',
        queryParameters: {'per_page': 1},
        // The token goes to api.github.com only, never to watched websites.
        options: Options(
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      // Private or missing repos and rate limits are not build failures.
      if (response.statusCode != 200) return MonitorStatus.unknown;
      return MonitorTarget.fromRuns(response.data as Map<String, dynamic>);
    } on DioException {
      return target.type == MonitorType.website
          ? MonitorStatus.down
          : MonitorStatus.unknown;
    }
  }
}
