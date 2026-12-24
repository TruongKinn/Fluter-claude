import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants/constants.dart';
import '../../../extensions/build_context_extension.dart';
import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../theme/app_theme.dart';
import '../../common/ui/providers/app_theme_mode_provider.dart';
import '../../common/ui/widgets/app_card.dart';
import '../../common/ui/widgets/hero_card.dart';
import '../../common/ui/widgets/progress_line.dart';
import '../../common/ui/widgets/section_title.dart';
import '../../monitor/model/monitor_target.dart';
import '../../monitor/ui/monitor_actions.dart';
import '../../monitor/ui/monitor_detail_screen.dart';
import '../../monitor/ui/view_model/monitor_view_model.dart';
import '../../monitor/ui/widgets/monitor_status_view.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../../snippets/ui/snippet_actions.dart';
import '../../snippets/ui/view_model/snippet_view_model.dart';
import '../../snippets/ui/widgets/snippet_card.dart';
import '../../study/model/deck.dart';
import '../../study/ui/study_actions.dart';
import '../../study/ui/view_model/study_view_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onOpenProjects});

  final VoidCallback onOpenProjects;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild on language change.
    context.locale;
    final profile = ref.watch(profileViewModelProvider).value?.profile;
    final projects = ref.watch(monitorViewModelProvider).value ?? [];
    final snippets = ref.watch(snippetsProvider).value ?? [];
    final known = ref.watch(knownCardsProvider).value ?? {};
    final pinned = snippets.where((s) => s.pinned).toList();
    final attention = projects
        .where((p) =>
            p.status == MonitorStatus.down ||
            p.status == MonitorStatus.running)
        .toList();
    // The first deck with something left to learn.
    final open = [
      for (final deck in decks)
        if (!deck.isPremium || profile.isPremium) deck,
    ];
    final next = open
            .where((d) => d.knownCount(known) < d.cards.length)
            .firstOrNull ??
        open.first;

    int count(MonitorStatus status) =>
        projects.where((p) => p.status == status).length;

    final String health;
    if (projects.isEmpty) {
      health = LocaleKeys.homeNoProjects.tr();
    } else if (count(MonitorStatus.down) > 0) {
      health = LocaleKeys.homeFailing
          .tr(args: ['${count(MonitorStatus.down)}']);
    } else if (projects.any((p) => p.status == null)) {
      health = LocaleKeys.statusChecking.tr();
    } else if (count(MonitorStatus.unknown) > 0) {
      health = LocaleKeys.homeUnknown
          .tr(args: ['${count(MonitorStatus.unknown)}']);
    } else {
      health = LocaleKeys.homeAllGood.tr();
    }

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 16,
          16,
          120,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.homeGreeting
                          .tr(args: [profile?.name ?? Constants.defaultName]),
                      style: AppTheme.body14
                          .copyWith(color: context.secondaryTextColor),
                    ),
                    Text(LocaleKeys.menuHome.tr(), style: AppTheme.title32),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => ref
                    .read(appThemeModeProvider.notifier)
                    .updateMode(context.isDarkMode
                        ? ThemeMode.light
                        : ThemeMode.dark),
                icon: Icon(context.isDarkMode
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined),
              ),
            ],
          ),
          const SizedBox(height: 16),
          HeroCard(
            onTap: onOpenProjects,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.homeHealth.tr()),
                const SizedBox(height: 8),
                Text(health, style: AppTheme.title24),
                const SizedBox(height: 8),
                Text(
                  LocaleKeys.homeCounts.tr(args: [
                    '${count(MonitorStatus.up)}',
                    '${count(MonitorStatus.down)}',
                    '${count(MonitorStatus.running)}',
                  ]),
                  style: AppTheme.title12,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _action(LocaleKeys.homeAddProject.tr(),
                  () => addMonitorTarget(context, ref)),
              const SizedBox(width: 8),
              _action(LocaleKeys.homeAddSnippet.tr(),
                  () => editSnippet(context, ref)),
              const SizedBox(width: 8),
              _action(
                  LocaleKeys.homeAddCard.tr(), () => addCard(context, ref)),
            ],
          ),
          if (attention.isNotEmpty) ...[
            const SizedBox(height: 8),
            SectionTitle(LocaleKeys.homeAttention.tr()),
            for (final item in attention)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AppCard(
                  onTap: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => MonitorDetailScreen(id: item.target.id),
                  )),
                  child: Row(
                    children: [
                      StatusDot(item.status),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.target.address,
                          style: AppTheme.title14,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        statusLabel(item.status),
                        style: AppTheme.title12.copyWith(
                            color: statusColor(context, item.status)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 8),
          SectionTitle(LocaleKeys.homeContinue.tr()),
          const SizedBox(height: 8),
          AppCard(
            onTap: () => openDeck(context, ref, next),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(next.title, style: AppTheme.title14)),
                    Text(
                      LocaleKeys.studyProgress.tr(args: [
                        '${next.knownCount(known)}',
                        '${next.cards.length}',
                      ]),
                      style: AppTheme.body12
                          .copyWith(color: context.secondaryTextColor),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ProgressLine(
                  done: next.knownCount(known),
                  total: next.cards.length,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SectionTitle(LocaleKeys.homePinned.tr()),
          const SizedBox(height: 8),
          if (pinned.isEmpty)
            Text(
              LocaleKeys.homePinnedHint.tr(),
              style: AppTheme.body14
                  .copyWith(color: context.secondaryTextColor),
            ),
          for (final snippet in pinned)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SnippetCard(snippet),
            ),
        ],
      ),
    );
  }

  Widget _action(String label, VoidCallback onTap) => Expanded(
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          child: Text(
            label,
            style: AppTheme.title12,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
}
