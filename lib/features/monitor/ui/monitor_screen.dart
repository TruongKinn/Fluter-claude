import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../theme/app_theme.dart';
import '../../common/ui/widgets/app_card.dart';
import '../../common/ui/widgets/common_empty_data.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../background/monitor_background.dart';
import '../model/monitor_target.dart';
import 'monitor_actions.dart';
import 'monitor_detail_screen.dart';
import 'view_model/monitor_view_model.dart';
import 'widgets/monitor_status_view.dart';

class MonitorScreen extends ConsumerStatefulWidget {
  const MonitorScreen({super.key});

  @override
  ConsumerState<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends ConsumerState<MonitorScreen> {
  late final Timer _timer;
  bool _alerts = false;
  MonitorStatus? _filter;

  @override
  void initState() {
    super.initState();
    MonitorBackground.isEnabled().then((value) {
      if (mounted) setState(() => _alerts = value);
    });
    // Only while the app is running. 15 min keeps within GitHub's rate limit.
    _timer = Timer.periodic(
      const Duration(minutes: 15),
      (_) => ref.read(monitorViewModelProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _toggleAlerts(bool enabled) async {
    final value = await MonitorBackground.setEnabled(enabled);
    if (mounted) setState(() => _alerts = value);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild on language change.
    context.locale;
    final all = ref.watch(monitorViewModelProvider).value ?? [];
    final items =
        all.where((i) => _filter == null || i.status == _filter).toList();
    final isPremium =
        ref.watch(profileViewModelProvider).value?.profile.isPremium ?? false;
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(
            header: LocaleKeys.menuMonitor.tr(),
            isShowBack: false,
            action: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => editGitHubToken(context, ref),
                  icon: const Icon(Icons.key),
                ),
                IconButton(
                  onPressed: () =>
                      ref.read(monitorViewModelProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh),
                ),
                IconButton(
                  onPressed: () => addMonitorTarget(context, ref),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(monitorViewModelProvider.notifier).refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      _filterChip(null, LocaleKeys.filterAll.tr()),
                      for (final status in [
                        MonitorStatus.up,
                        MonitorStatus.down,
                        MonitorStatus.running,
                      ])
                        _filterChip(status, statusLabel(status)),
                    ],
                  ),
                  // Background checks exist on Android only.
                  if ((!kIsWeb && defaultTargetPlatform == TargetPlatform.android))
                    Card(
                      child: SwitchListTile(
                        value: _alerts,
                        onChanged: _toggleAlerts,
                        title: Text(LocaleKeys.monitorAlerts.tr()),
                        subtitle: Text(_alerts
                            ? LocaleKeys.monitorAlertsOn.tr()
                            : LocaleKeys.monitorAlertsOff.tr()),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (items.isEmpty) const CommonEmptyData(),
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _MonitorCard(item),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    isPremium
                        ? LocaleKeys.monitorQuotaPro.tr()
                        : LocaleKeys.monitorQuotaFree
                            .tr(args: ['${all.length}', '$freeMonitorLimit']),
                    textAlign: TextAlign.center,
                    style: AppTheme.body12
                        .copyWith(color: context.secondaryTextColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(MonitorStatus? status, String label) => ChoiceChip(
        label: Text(label),
        selected: _filter == status,
        onSelected: (_) => setState(() => _filter = status),
      );
}

class _MonitorCard extends StatelessWidget {
  const _MonitorCard(this.item);

  final MonitorItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => MonitorDetailScreen(id: item.target.id),
      )),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                style: AppTheme.title12
                    .copyWith(color: statusColor(context, item.status)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  monitorSubtitle(item),
                  style: AppTheme.body12
                      .copyWith(color: context.secondaryTextColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              HistoryBars(item.record.history),
            ],
          ),
        ],
      ),
    );
  }
}

String monitorSubtitle(MonitorItem item) =>
    item.target.type == MonitorType.website
        ? LocaleKeys.monitorWebsite.tr()
        : item.record.branch ?? 'GitHub';
