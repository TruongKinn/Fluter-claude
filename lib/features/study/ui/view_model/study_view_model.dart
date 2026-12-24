import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/local/json_list_store.dart';
import '../../../common/ui/providers/auth_user_provider.dart';
import '../../model/deck.dart';

/// Ids of the cards the user marked as known.
final knownCardsProvider =
    AsyncNotifierProvider<KnownCards, Set<String>>(KnownCards.new);

class KnownCards extends AsyncNotifier<Set<String>> {
  static const _store = JsonListStore('known_cards_v2');

  @override
  Future<Set<String>> build() async {
    ref.watch(authUserIdProvider);
    return {for (final item in await _store.read()) item['id'] as String};
  }

  Future<void> mark(String cardId, {required bool known}) async {
    final next = {...await future};
    known ? next.add(cardId) : next.remove(cardId);
    state = AsyncData(next);
    await _store.write([
      for (final id in next) {'id': id},
    ]);
  }
}

const myDeckId = 'mine';

/// Cards written by the user.
final myCardsProvider =
    AsyncNotifierProvider<MyCards, List<Flashcard>>(MyCards.new);

class MyCards extends AsyncNotifier<List<Flashcard>> {
  static const _store = JsonListStore('my_cards_key');

  @override
  Future<List<Flashcard>> build() async {
    ref.watch(authUserIdProvider);
    return (await _store.read()).map(Flashcard.fromJson).toList();
  }

  Future<void> add(String question, String answer) async => _update([
        ...await future,
        Flashcard(
          question,
          answer,
          id: DateTime.now().microsecondsSinceEpoch.toString(),
        ),
      ]);

  Future<void> remove(String id) async => _update([
        for (final card in await future)
          if (card.id != id) card,
      ]);

  Future<void> _update(List<Flashcard> cards) async {
    state = AsyncData(cards);
    await _store.write([for (final card in cards) card.toJson()]);
  }
}
