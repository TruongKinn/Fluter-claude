import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../common/ui/widgets/form_sheet.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../model/deck.dart';
import 'deck_screen.dart';
import 'view_model/study_view_model.dart';

Future<void> addCard(BuildContext context, WidgetRef ref) async {
  final values = await showFormSheet(
    context,
    title: LocaleKeys.studyAddCard.tr(),
    fields: [
      FormSheetField(LocaleKeys.studyQuestion.tr(), maxLines: 3),
      FormSheetField(LocaleKeys.studyAnswer.tr(), maxLines: 5),
    ],
  );
  if (values == null || values.any((v) => v.isEmpty)) return;
  await ref.read(myCardsProvider.notifier).add(values[0], values[1]);
}

/// Opens a deck, or the paywall, or the new card form for an empty deck.
void openDeck(BuildContext context, WidgetRef ref, Deck deck) {
  if (deck.cards.isEmpty) {
    addCard(context, ref);
    return;
  }
  final isPremium =
      ref.read(profileViewModelProvider).value?.profile.isPremium ?? false;
  if (deck.isPremium && !isPremium) {
    context.push(Routes.premium);
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => DeckScreen(deck: deck),
  ));
}
