import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../common/ui/widgets/form_sheet.dart';
import '../model/snippet.dart';
import 'view_model/snippet_view_model.dart';

Future<void> editSnippet(
  BuildContext context,
  WidgetRef ref, [
  Snippet? snippet,
]) async {
  final values = await showFormSheet(
    context,
    title: LocaleKeys.snippetEdit.tr(),
    fields: [
      FormSheetField(LocaleKeys.snippetTitle.tr(),
          initial: snippet?.title ?? ''),
      FormSheetField(LocaleKeys.snippetCode.tr(),
          initial: snippet?.code ?? '', maxLines: 6),
      FormSheetField(LocaleKeys.snippetTags.tr(),
          initial: snippet?.tags ?? ''),
    ],
  );
  if (values == null || !context.mounted) return;
  if (values[0].isEmpty || values[1].isEmpty) {
    context.showErrorSnackBar(LocaleKeys.validatorRequiredField.tr());
    return;
  }
  await ref.read(snippetsProvider.notifier).save(Snippet(
        id: snippet?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: values[0],
        code: values[1],
        tags: values[2],
        pinned: snippet?.pinned ?? false,
      ));
}
