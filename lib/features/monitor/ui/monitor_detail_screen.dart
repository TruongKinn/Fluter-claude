import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../theme/app_theme.dart';
import '../../common/ui/widgets/app_card.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../common/ui/widgets/hero_card.dart';
import '../../common/ui/widgets/section_title.dart';
import '../model/monitor_target.dart';
import 'monitor_screen.dart';
import 'view_model/monitor_view_model.dart';
import 'widgets/monitor_status_view.dart';

class MonitorDetailScreen extends ConsumerWidget {
  const MonitorDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(monitorViewModelProvider).value ?? [];
    final item = items.where((i) => i.target.id == id).firstOrNull;
    // Removed while this screen was closing.
    if (item == null) return const Scaffold();
    final record = item.record;
    final average = record.averageSeconds;
    final rate = record.successRate;
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(header: item.target.address),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(monitorSubtitle(item)),
                      const SizedBox(height: 8),
                      Text(statusLabel(item.status), style: AppTheme.title24),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionTitle(LocaleKeys.monitorHistory.tr()),
                const SizedBox(height: 8),
                AppCard(
                  child: record.history.isEmpty
                      ? Text(LocaleKeys.monitorNoHistory.tr())
                      : FittedBox(
                          child: HistoryBars(
                            record.history,
                            height: 48,
                            barWidth: 32,
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                AppCard(
                  child: Column(
                    children: [
                      // Only GitHub runs have a duration.
                      if (average != null) ...[
                        _stat(
                          LocaleKeys.monitorAverage.tr(),
                          '${average ~/ 60}m ${average % 60}s',
                        ),
                        const SizedBox(height: 16),
                      ],
                      _stat(
                        LocaleKeys.monitorSuccessRate.tr(),
                        rate == null ? '-' : '$rate%',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref
                      .read(monitorViewModelProvider.notifier)
                      .check(id),
                  child: Text(LocaleKeys.monitorCheckNow.tr()),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.tryLaunchUrl(
                    item.target.type == MonitorType.website
                        ? item.target.address
                        : 'https://github.com/${item.target.address}/actions',
                  ),
                  child: Text(LocaleKeys.monitorOpen.tr()),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    ref.read(monitorViewModelProvider.notifier).remove(id);
                  },
                  child: Text(
                    LocaleKeys.monitorRemove.tr(),
                    style: TextStyle(color: context.skin.bad),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Row(
        children: [
          Expanded(child: Text(label, style: AppTheme.body14)),
          Text(value, style: AppTheme.title14),
        ],
      );
}
