import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../common/ui/widgets/common_empty_data.dart';
import '../../common/ui/widgets/common_header.dart';
import '../../common/ui/widgets/form_dialog.dart';
import '../model/snippet.dart';
import 'view_model/snippet_view_model.dart';

class SnippetScreen extends ConsumerStatefulWidget {
  const SnippetScreen({super.key});

  @override
  ConsumerState<SnippetScreen> createState() => _SnippetScreenState();
}

class _SnippetScreenState extends ConsumerState<SnippetScreen> {
  String _query = '';

  Future<void> _edit([Snippet? snippet]) async {
    final values = await showDialog<List<String>>(
      context: context,
      builder: (_) => FormDialog(
        title: LocaleKeys.snippetEdit.tr(),
        fields: [
          FormDialogField(LocaleKeys.snippetTitle.tr(),
              initial: snippet?.title ?? ''),
          FormDialogField(LocaleKeys.snippetCode.tr(),
              initial: snippet?.code ?? '', maxLines: 6),
          FormDialogField(LocaleKeys.snippetTags.tr(),
              initial: snippet?.tags ?? ''),
        ],
      ),
    );
    if (values == null || !mounted) return;
    if (values[0].isEmpty || values[1].isEmpty) {
      context.showErrorSnackBar(LocaleKeys.validatorRequiredField.tr());
      return;
    }
    await ref.read(snippetsProvider.notifier).save(Snippet(
          id: snippet?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
          title: values[0],
          code: values[1],
          tags: values[2],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(snippetsProvider).value ?? [];
    final items = all.where((s) => s.matches(_query)).toList();
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(
            header: LocaleKeys.menuSnippets.tr(),
            isShowBack: false,
            action: IconButton(onPressed: _edit, icon: const Icon(Icons.add)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: LocaleKeys.snippetSearch.tr(),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                if (items.isEmpty) const CommonEmptyData(),
                for (final snippet in items)
                  Card(
                    child: ListTile(
                      title: Text(snippet.title),
                      subtitle: Text(
                        snippet.code,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      onTap: () => _edit(snippet),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy),
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: snippet.code));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text(LocaleKeys.snippetCopied.tr())),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => ref
                                .read(snippetsProvider.notifier)
                                .remove(snippet.id),
                          ),
                        ],
                      ),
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
