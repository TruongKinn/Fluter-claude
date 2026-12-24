import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../common/ui/widgets/form_dialog.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../model/deck.dart';
import 'deck_screen.dart';
import 'view_model/study_view_model.dart';

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  Future<void> _addCard(BuildContext context, WidgetRef ref) async {
    final values = await showDialog<List<String>>(
      context: context,
      builder: (_) => FormDialog(
        title: LocaleKeys.studyAddCard.tr(),
        fields: [
          FormDialogField(LocaleKeys.studyQuestion.tr(), maxLines: 3),
          FormDialogField(LocaleKeys.studyAnswer.tr(), maxLines: 5),
        ],
      ),
    );
    if (values == null || values.any((v) => v.isEmpty)) return;
    await ref.read(myCardsProvider.notifier).add(values[0], values[1]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final known = ref.watch(knownCardsProvider).value ?? {};
    final isPremium =
        ref.watch(profileViewModelProvider).value?.profile.isPremium ?? false;
    final mine = Deck(
      id: myDeckId,
      title: LocaleKeys.studyMyCards.tr(),
      isPremium: false,
      cards: ref.watch(myCardsProvider).value ?? [],
    );
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(
            header: LocaleKeys.menuStudy.tr(),
            isShowBack: false,
            action: IconButton(
              onPressed: () => _addCard(context, ref),
              icon: const Icon(Icons.add),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              children: [
                for (final deck in [mine, ...decks])
                  Card(
                    child: ListTile(
                      title: Text(deck.title),
                      subtitle: Text(LocaleKeys.studyProgress.tr(args: [
                        '${deck.knownCount(known)}',
                        '${deck.cards.length}',
                      ])),
                      trailing: Icon(deck.isPremium && !isPremium
                          ? Icons.lock_outline
                          : Icons.chevron_right),
                      onTap: () {
                        if (deck.cards.isEmpty) {
                          _addCard(context, ref);
                          return;
                        }
                        if (deck.isPremium && !isPremium) {
                          context.push(Routes.premium);
                          return;
                        }
                        Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => DeckScreen(deck: deck),
                        ));
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
