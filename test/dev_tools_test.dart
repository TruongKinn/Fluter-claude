import 'package:flutter_mvvm_riverpod/features/monitor/model/monitor_target.dart';
import 'package:flutter_mvvm_riverpod/features/snippets/model/snippet.dart';
import 'package:flutter_mvvm_riverpod/features/study/model/deck.dart';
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
}
