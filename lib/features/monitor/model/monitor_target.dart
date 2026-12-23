enum MonitorType { github, website }

enum MonitorStatus { up, down, running, unknown }

class MonitorTarget {
  const MonitorTarget({
    required this.id,
    required this.type,
    required this.address,
  });

  final String id;
  final MonitorType type;

  /// `owner/repo` for GitHub, an http(s) URL for a website.
  final String address;

  /// Returns the target type for user input, or null when it is not valid.
  static MonitorType? detect(String input) {
    final uri = Uri.tryParse(input);
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      return MonitorType.website;
    }
    if (RegExp(r'^[\w.-]+/[\w.-]+$').hasMatch(input)) {
      return MonitorType.github;
    }
    return null;
  }

  /// Status of the newest run in a GitHub "list workflow runs" response.
  static MonitorStatus fromRuns(Map<String, dynamic> json) {
    final runs = json['workflow_runs'] as List? ?? const [];
    if (runs.isEmpty) return MonitorStatus.unknown;
    final run = runs.first as Map<String, dynamic>;
    if (run['status'] != 'completed') return MonitorStatus.running;
    return switch (run['conclusion']) {
      'success' => MonitorStatus.up,
      'failure' || 'timed_out' || 'startup_failure' => MonitorStatus.down,
      _ => MonitorStatus.unknown,
    };
  }

  factory MonitorTarget.fromJson(Map<String, dynamic> json) => MonitorTarget(
        id: json['id'] as String,
        type: MonitorType.values.byName(json['type'] as String),
        address: json['address'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'type': type.name, 'address': address};
}
