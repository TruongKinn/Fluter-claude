import 'package:dio/dio.dart';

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

  Future<MonitorStatus> check(MonitorTarget target) async {
    try {
      if (target.type == MonitorType.website) {
        final response = await _dio.get<dynamic>(target.address);
        final code = response.statusCode ?? 0;
        return code >= 200 && code < 400
            ? MonitorStatus.up
            : MonitorStatus.down;
      }
      final response = await _dio.get<dynamic>(
        'https://api.github.com/repos/${target.address}/actions/runs',
        queryParameters: {'per_page': 1},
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
