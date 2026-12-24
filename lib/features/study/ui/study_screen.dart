import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../theme/app_theme.dart';
import '../../common/ui/widgets/app_card.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../common/ui/widgets/hero_card.dart';
import '../../common/ui/widgets/progress_line.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../model/deck.dart';
import 'study_actions.dart';
import 'view_model/study_view_model.dart';

const _glyphs = {
  'flutter': '{ }',
  'git': 'git',
  'java': 'jvm',
  'angular': 'ng',
  myDeckId: '+',
};

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild on language change.
    context.locale;
    final known = ref.watch(knownCardsProvider).value ?? {};
    final isPremium =
        ref.watch(profileViewModelProvider).value?.profile.isPremium ?? false;
    final mine = Deck(
      id: myDeckId,
      title: LocaleKeys.studyMyCards.tr(),
      isPremium: false,
      cards: ref.watch(myCardsProvider).value ?? [],
    );
    final all = [...decks, mine];
    final total = all.fold(0, (sum, d) => sum + d.cards.length);
    final done = all.fold(0, (sum, d) => sum + d.knownCount(known));
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(
            header: LocaleKeys.menuStudy.tr(),
            isShowBack: false,
            action: IconButton(
              onPressed: () => addCard(context, ref),
              icon: const Icon(Icons.add),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              children: [
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(LocaleKeys.studyProgressTitle.tr()),
                      const SizedBox(height: 8),
                      Text(
                        LocaleKeys.studyTotal.tr(args: ['$done', '$total']),
                        style: AppTheme.title32,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1,
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final deck in all)
                      _DeckTile(
                        deck: deck,
                        known: deck.knownCount(known),
                        locked: deck.isPremium && !isPremium,
                        onTap: () => openDeck(context, ref, deck),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({
    required this.deck,
    required this.known,
    required this.locked,
    required this.onTap,
  });

  final Deck deck;
  final int known;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _glyphs[deck.id] ?? '?',
            style: AppTheme.title20.copyWith(color: context.accentColor),
          ),
          const Spacer(),
          Text(
            deck.title,
            style: AppTheme.title14,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            locked
                ? LocaleKeys.studyNeedsPro.tr()
                : LocaleKeys.studyProgress
                    .tr(args: ['$known', '${deck.cards.length}']),
            style: AppTheme.body12.copyWith(color: context.secondaryTextColor),
          ),
          const SizedBox(height: 8),
          ProgressLine(done: known, total: deck.cards.length),
        ],
      ),
    );
  }
}
