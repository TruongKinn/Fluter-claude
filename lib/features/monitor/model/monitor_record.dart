import 'monitor_target.dart';

const monitorHistoryLength = 8;

/// The answer of one check.
class MonitorCheck {
  const MonitorCheck(
    this.status, {
    this.history,
    this.averageSeconds,
    this.branch,
  });

  final MonitorStatus status;

  /// Oldest first. Null when the source has no history of its own.
  final List<MonitorStatus>? history;
  final int? averageSeconds;
  final String? branch;

  factory MonitorCheck.fromRuns(Map<String, dynamic> json) {
    final runs = [
      for (final run in json['workflow_runs'] as List? ?? const [])
        run as Map<String, dynamic>,
    ].take(monitorHistoryLength).toList();
    final durations = <int>[];
    for (final run in runs) {
      if (run['status'] != 'completed') continue;
      final start = DateTime.tryParse(run['run_started_at'] as String? ?? '');
      final end = DateTime.tryParse(run['updated_at'] as String? ?? '');
      if (start != null && end != null && !end.isBefore(start)) {
        durations.add(end.difference(start).inSeconds);
      }
    }
    return MonitorCheck(
      MonitorTarget.fromRuns(json),
      history: [
        for (final run in runs.reversed)
          MonitorTarget.fromRuns({
            'workflow_runs': [run],
          }),
      ],
      averageSeconds: durations.isEmpty
          ? null
          : durations.reduce((a, b) => a + b) ~/ durations.length,
      branch: runs.isEmpty ? null : runs.first['head_branch'] as String?,
    );
  }
}

/// What is remembered about a target between app starts.
class MonitorRecord {
  const MonitorRecord({
    this.status,
    this.history = const [],
    this.averageSeconds,
    this.branch,
  });

  /// Last conclusive status.
  final MonitorStatus? status;

  /// Oldest first.
  final List<MonitorStatus> history;
  final int? averageSeconds;
  final String? branch;

  /// Share of finished runs that passed, in percent.
  int? get successRate {
    final up = history.where((s) => s == MonitorStatus.up).length;
    final down = history.where((s) => s == MonitorStatus.down).length;
    return up + down == 0 ? null : (up * 100 / (up + down)).round();
  }

  MonitorRecord apply(MonitorCheck check) {
    final conclusive = check.status != MonitorStatus.unknown;
    final next = check.history ??
        [...history, if (conclusive) check.status];
    return MonitorRecord(
      status: conclusive ? check.status : status,
      history: next.length > monitorHistoryLength
          ? next.sublist(next.length - monitorHistoryLength)
          : next,
      averageSeconds: check.averageSeconds ?? averageSeconds,
      branch: check.branch ?? branch,
    );
  }

  factory MonitorRecord.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String?;
    return MonitorRecord(
      status: status == null ? null : MonitorStatus.values.byName(status),
      history: [
        for (final s in json['history'] as List? ?? const [])
          MonitorStatus.values.byName(s as String),
      ],
      averageSeconds: json['averageSeconds'] as int?,
      branch: json['branch'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status?.name,
        'history': [for (final s in history) s.name],
        'averageSeconds': averageSeconds,
        'branch': branch,
      };
}
