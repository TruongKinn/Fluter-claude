import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/local/json_list_store.dart';
import '../../../common/ui/providers/auth_user_provider.dart';
import '../../model/snippet.dart';

final snippetsProvider =
    AsyncNotifierProvider<Snippets, List<Snippet>>(Snippets.new);

class Snippets extends AsyncNotifier<List<Snippet>> {
  static const _store = JsonListStore('snippets_key');

  @override
  Future<List<Snippet>> build() async {
    ref.watch(authUserIdProvider);
    return (await _store.read()).map(Snippet.fromJson).toList();
  }

  Future<void> save(Snippet snippet) async {
    final items = await future;
    final isNew = items.every((s) => s.id != snippet.id);
    await _update([
      if (isNew) snippet,
      for (final s in items) s.id == snippet.id ? snippet : s,
    ]);
  }

  Future<void> remove(String id) async => _update([
        for (final s in await future)
          if (s.id != id) s,
      ]);

  Future<void> _update(List<Snippet> items) async {
    state = AsyncData(items);
    await _store.write([for (final s in items) s.toJson()]);
  }
}
