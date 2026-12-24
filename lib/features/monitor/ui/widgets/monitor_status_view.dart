import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../extensions/build_context_extension.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../model/monitor_record.dart';
import '../../model/monitor_target.dart';

Color statusColor(BuildContext context, MonitorStatus? status) =>
    switch (status) {
      MonitorStatus.up => context.skin.ok,
      MonitorStatus.down => context.skin.bad,
      MonitorStatus.running => context.skin.warn,
      MonitorStatus.unknown || null => context.secondaryTextColor,
    };

String statusLabel(MonitorStatus? status) => switch (status) {
      MonitorStatus.up => LocaleKeys.statusUp.tr(),
      MonitorStatus.down => LocaleKeys.statusDown.tr(),
      MonitorStatus.running => LocaleKeys.statusRunning.tr(),
      MonitorStatus.unknown => LocaleKeys.statusUnknown.tr(),
      null => LocaleKeys.statusChecking.tr(),
    };

class StatusDot extends StatelessWidget {
  const StatusDot(this.status, {super.key});

  final MonitorStatus? status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: statusColor(context, status),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Always [monitorHistoryLength] bars, the newest on the right.
class HistoryBars extends StatelessWidget {
  const HistoryBars(
    this.history, {
    super.key,
    this.height = 16,
    this.barWidth = 8,
  });

  final List<MonitorStatus> history;
  final double height;
  final double barWidth;

  @override
  Widget build(BuildContext context) {
    final missing = monitorHistoryLength - history.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < monitorHistoryLength; i++)
          Container(
            width: barWidth,
            height: height,
            margin: const EdgeInsets.only(left: 2),
            decoration: BoxDecoration(
              color: i < missing
                  ? context.dividerColor
                  : statusColor(context, history[i - missing]),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
