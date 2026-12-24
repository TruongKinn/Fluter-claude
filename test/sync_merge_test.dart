import 'package:flutter_mvvm_riverpod/features/common/local/sync_merge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const local = [
    {'id': 'a'},
  ];
  const remote = [
    {'id': 'b'},
  ];

  List<dynamic> ids({String? owner, int localUpdated = 0}) => mergeLists(
        local: local,
        localUpdated: localUpdated,
        owner: owner,
        userId: 'me',
        remote: remote,
        remoteUpdated: 5,
      ).map((item) => item['id']).toList();

  test('keeps guest data on first sign-in', () {
    expect(ids(), ['b', 'a']);
  });

  test('takes the newer side for the same account', () {
    expect(ids(owner: 'me'), ['b']);
    expect(ids(owner: 'me', localUpdated: 10), ['a']);
  });

  test('never mixes data between accounts', () {
    expect(ids(owner: 'someone', localUpdated: 10), ['b']);
  });
}
