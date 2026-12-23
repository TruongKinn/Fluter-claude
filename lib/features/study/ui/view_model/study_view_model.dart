import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ids of the cards the user marked as known.
final knownCardsProvider =
    AsyncNotifierProvider<KnownCards, Set<String>>(KnownCards.new);

class KnownCards extends AsyncNotifier<Set<String>> {
  static const _key = 'known_cards_key';

  @override
  Future<Set<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? []).toSet();
  }

  Future<void> mark(String cardId, {required bool known}) async {
    final next = {...await future};
    known ? next.add(cardId) : next.remove(cardId);
    state = AsyncData(next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next.toList());
  }
}
