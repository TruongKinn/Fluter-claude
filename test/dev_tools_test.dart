import 'package:flutter/material.dart';
import 'package:flutter_mvvm_riverpod/features/monitor/model/monitor_record.dart';
import 'package:flutter_mvvm_riverpod/features/monitor/model/monitor_target.dart';
import 'package:flutter_mvvm_riverpod/features/snippets/model/snippet.dart';
import 'package:flutter_mvvm_riverpod/features/study/model/deck.dart';
import 'package:flutter_mvvm_riverpod/theme/app_palette.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects the monitor type from the input', () {
    expect(MonitorTarget.detect('flutter/flutter'), MonitorType.github);
    expect(MonitorTarget.detect('https://dart.dev'), MonitorType.website);
    expect(MonitorTarget.detect('not a target'), isNull);
    expect(MonitorTarget.detect('ftp://example.com'), isNull);
  });

  test('reads the newest workflow run', () {
    MonitorStatus of(String status, String? conclusion) =>
        MonitorTarget.fromRuns({
          'workflow_runs': [
            {'status': status, 'conclusion': conclusion},
          ],
        });

    expect(of('completed', 'success'), MonitorStatus.up);
    expect(of('completed', 'failure'), MonitorStatus.down);
    expect(of('queued', null), MonitorStatus.running);
    expect(MonitorTarget.fromRuns({}), MonitorStatus.unknown);
  });

  test('searches snippets by title, code and tags', () {
    const snippet =
        Snippet(id: '1', title: 'Undo', code: 'git reset', tags: 'VCS');
    expect(snippet.matches('vcs'), isTrue);
    expect(snippet.matches('RESET'), isTrue);
    expect(snippet.matches('docker'), isFalse);
  });

  test('counts known cards per deck', () {
    final deck = decks.first;
    expect(deck.knownCount({deck.cardId(0), 'other:0'}), 1);
  });

  test('builds history and build time from workflow runs', () {
    Map<String, dynamic> run(String conclusion, int seconds) => {
          'status': 'completed',
          'conclusion': conclusion,
          'head_branch': 'main',
          'run_started_at': '2026-01-01T00:00:00Z',
          'updated_at': DateTime.utc(2026, 1, 1, 0, 0, seconds)
              .toIso8601String(),
        };

    // GitHub lists the newest run first.
    final check = MonitorCheck.fromRuns({
      'workflow_runs': [run('failure', 30), run('success', 10)],
    });

    expect(check.status, MonitorStatus.down);
    expect(check.history, [MonitorStatus.up, MonitorStatus.down]);
    expect(check.averageSeconds, 20);
    expect(check.branch, 'main');
  });

  test('keeps the last known result and the newest eight checks', () {
    var record = const MonitorRecord();
    for (var i = 0; i < 10; i++) {
      record = record.apply(const MonitorCheck(MonitorStatus.up));
    }
    record = record.apply(const MonitorCheck(MonitorStatus.down));
    record = record.apply(const MonitorCheck(MonitorStatus.unknown));

    expect(record.status, MonitorStatus.down);
    expect(record.history.length, monitorHistoryLength);
    expect(record.history.last, MonitorStatus.down);
    expect(record.successRate, 88);
    expect(MonitorRecord.fromJson(record.toJson()).history, record.history);
  });

  test('pins snippets and splits their tags', () {
    final snippet = const Snippet(
            id: '1', title: 'Undo', code: 'git reset', tags: '#git, vcs')
        .copyWith(pinned: true);

    expect(snippet.tagList, ['git', 'vcs']);
    expect(Snippet.fromJson(snippet.toJson()).pinned, isTrue);
  });

  test('has ten free and six premium themes', () {
    expect(appPalettes.where((p) => !p.isPremium).length, 10);
    expect(appPalettes.where((p) => p.isPremium).length, 6);
    expect(appPalettes.map((p) => p.id).toSet().length, 16);
  });

  test('falls back from a premium theme that is no longer paid', () {
    expect(effectivePalette('gold', isPremium: false).id, 'violet');
    expect(effectivePalette('gold', isPremium: true).id, 'gold');
    expect(effectivePalette('gold', isPremium: null).id, 'gold');
    expect(effectivePalette('ocean', isPremium: false).id, 'ocean');
  });

  test('keeps text readable in every theme', () {
    double contrast(Color a, Color b) {
      final high = a.computeLuminance() + 0.05;
      final low = b.computeLuminance() + 0.05;
      return high > low ? high / low : low / high;
    }

    for (final palette in appPalettes) {
      for (final c in [palette.light, palette.dark]) {
        expect(contrast(c.fg, c.bg), greaterThan(4.5), reason: palette.id);
        expect(contrast(c.sub, c.card), greaterThan(4.5), reason: palette.id);
        expect(contrast(c.onAccent, c.accent), greaterThan(4.5),
            reason: palette.id);
      }
      for (final stop in palette.hero) {
        expect(contrast(palette.heroForeground, stop), greaterThan(4.5),
            reason: palette.id);
      }
    }
  });
}
