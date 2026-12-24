import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../common/ui/widgets/form_sheet.dart';
import '../../profile/ui/view_model/profile_view_model.dart';
import '../model/monitor_target.dart';
import 'view_model/monitor_view_model.dart';

Future<void> addMonitorTarget(BuildContext context, WidgetRef ref) async {
  final count = (await ref.read(monitorViewModelProvider.future)).length;
  if (!context.mounted) return;
  final isPremium =
      ref.read(profileViewModelProvider).value?.profile.isPremium ?? false;
  if (!isPremium && count >= freeMonitorLimit) {
    context.push(Routes.premium);
    return;
  }
  final values = await showFormSheet(
    context,
    title: LocaleKeys.monitorAdd.tr(),
    fields: [FormSheetField(LocaleKeys.monitorAddressHint.tr())],
  );
  if (values == null || !context.mounted) return;
  final type = MonitorTarget.detect(values.first);
  if (type == null) {
    context.showErrorSnackBar(LocaleKeys.monitorInvalidAddress.tr());
    return;
  }
  await ref.read(monitorViewModelProvider.notifier).add(type, values.first);
}

Future<void> editGitHubToken(BuildContext context, WidgetRef ref) async {
  final values = await showFormSheet(
    context,
    title: LocaleKeys.monitorToken.tr(),
    fields: [
      FormSheetField(LocaleKeys.monitorTokenHint.tr(), obscure: true),
    ],
  );
  if (values == null) return;
  await ref.read(monitorViewModelProvider.notifier).setToken(values.first);
}
