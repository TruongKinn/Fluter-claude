import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../theme/app_theme.dart';
import '../../home/ui/home_screen.dart';
import '../../monitor/ui/monitor_screen.dart';
import '../../profile/ui/profile_screen.dart';
import '../../snippets/ui/snippet_screen.dart';
import '../../study/ui/study_screen.dart';
import '../model/main_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  MainTab _tab = MainTab.home;

  void _select(MainTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _tab.index,
            children: [
              HomeScreen(onOpenProjects: () => _select(MainTab.monitor)),
              const MonitorScreen(),
              const StudyScreen(),
              const SnippetScreen(),
              const ProfileScreen(),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 8,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    for (final tab in MainTab.values)
                      Expanded(
                        child: _NavItem(
                          tab: tab,
                          selected: tab == _tab,
                          onTap: () => _select(tab),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final MainTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.accentColor : context.secondaryTextColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(tab.iconData, color: color),
            Text(
              context.tr(tab.labelKey),
              style: AppTheme.title10.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
