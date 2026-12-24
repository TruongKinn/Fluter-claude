import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../common/ui/widgets/common_empty_data.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../common/ui/widgets/form_dialog.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../background/monitor_background.dart';
import '../model/monitor_target.dart';
import 'view_model/monitor_view_model.dart';

class MonitorScreen extends ConsumerStatefulWidget {
  const MonitorScreen({super.key});

  @override
  ConsumerState<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends ConsumerState<MonitorScreen> {
  late final Timer _timer;
  bool _alerts = false;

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

  Future<void> _toggleAlerts() async {
    final value = await MonitorBackground.setEnabled(!_alerts);
    if (mounted) setState(() => _alerts = value);
  }

  Future<void> _editToken() async {
    final values = await showDialog<List<String>>(
      context: context,
      builder: (_) => FormDialog(
        title: LocaleKeys.monitorToken.tr(),
        fields: [
          FormDialogField(LocaleKeys.monitorTokenHint.tr(), obscure: true),
        ],
      ),
    );
    if (values == null) return;
    await ref.read(monitorViewModelProvider.notifier).setToken(values.first);
  }

  Future<void> _add() async {
    final count = ref.read(monitorViewModelProvider).value?.length ?? 0;
    final isPremium =
        ref.read(profileViewModelProvider).value?.profile.isPremium ?? false;
    if (!isPremium && count >= freeMonitorLimit) {
      context.push(Routes.premium);
      return;
    }
    final values = await showDialog<List<String>>(
      context: context,
      builder: (_) => FormDialog(
        title: LocaleKeys.monitorAdd.tr(),
        fields: [FormDialogField(LocaleKeys.monitorAddressHint.tr())],
      ),
    );
    if (values == null || !mounted) return;
    final type = MonitorTarget.detect(values.first);
    if (type == null) {
      context.showErrorSnackBar(LocaleKeys.monitorInvalidAddress.tr());
      return;
    }
    await ref
        .read(monitorViewModelProvider.notifier)
        .add(type, values.first);
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(monitorViewModelProvider).value ?? [];
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(
            header: LocaleKeys.menuMonitor.tr(),
            isShowBack: false,
            action: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (Platform.isAndroid)
                  IconButton(
                    onPressed: _toggleAlerts,
                    icon: Icon(_alerts
                        ? Icons.notifications_active
                        : Icons.notifications_off_outlined),
                  ),
                IconButton(
                    onPressed: _editToken, icon: const Icon(Icons.key)),
                IconButton(onPressed: _add, icon: const Icon(Icons.add)),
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
                  if (items.isEmpty) const CommonEmptyData(),
                  for (final item in items)
                    Card(
                      child: ListTile(
                        leading: _statusIcon(item.status),
                        title: Text(item.target.address),
                        subtitle: Text(_statusLabel(item.status)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref
                              .read(monitorViewModelProvider.notifier)
                              .remove(item.target.id),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusIcon(MonitorStatus? status) => switch (status) {
        MonitorStatus.up => const Icon(Icons.check_circle, color: Colors.green),
        MonitorStatus.down => const Icon(Icons.error, color: Colors.red),
        MonitorStatus.running => const Icon(Icons.sync, color: Colors.orange),
        MonitorStatus.unknown => const Icon(Icons.help, color: Colors.grey),
        null => const Icon(Icons.hourglass_empty),
      };

  String _statusLabel(MonitorStatus? status) => switch (status) {
        MonitorStatus.up => LocaleKeys.statusUp.tr(),
        MonitorStatus.down => LocaleKeys.statusDown.tr(),
        MonitorStatus.running => LocaleKeys.statusRunning.tr(),
        MonitorStatus.unknown => LocaleKeys.statusUnknown.tr(),
        null => LocaleKeys.statusChecking.tr(),
      };
}
