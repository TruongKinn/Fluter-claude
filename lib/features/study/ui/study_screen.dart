import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../model/deck.dart';
import 'deck_screen.dart';
import 'view_model/study_view_model.dart';

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final known = ref.watch(knownCardsProvider).value ?? {};
    final isPremium =
        ref.watch(profileViewModelProvider).value?.profile.isPremium ?? false;
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(header: LocaleKeys.menuStudy.tr(), isShowBack: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              children: [
                for (final deck in decks)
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
