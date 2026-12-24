import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../common/ui/widgets/common_empty_data.dart';
import '../../common/ui/widgets/common_header.dart';
import '../model/snippet.dart';
import 'snippet_actions.dart';
import 'view_model/snippet_view_model.dart';
import 'widgets/snippet_card.dart';

class SnippetScreen extends ConsumerStatefulWidget {
  const SnippetScreen({super.key});

  @override
  ConsumerState<SnippetScreen> createState() => _SnippetScreenState();
}

class _SnippetScreenState extends ConsumerState<SnippetScreen> {
  String _query = '';
  String? _tag;

  @override
  Widget build(BuildContext context) {
    // Rebuild on language change.
    context.locale;
    final all = ref.watch(snippetsProvider).value ?? [];
    final tags = {for (final s in all) ...s.tagList};
    // The selected tag may have been deleted with its last snippet.
    final tag = tags.contains(_tag) ? _tag : null;
    final items = all
        .where((s) =>
            s.matches(_query) && (tag == null || s.tagList.contains(tag)))
        .toList();
    return Scaffold(
      body: Column(
        children: [
          CommonHeader(
            header: LocaleKeys.menuSnippets.tr(),
            isShowBack: false,
            action: IconButton(
              onPressed: () => editSnippet(context, ref),
              icon: const Icon(Icons.add),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: LocaleKeys.snippetSearch.tr(),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 8),
                if (tags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: [
                      _tagChip(null, LocaleKeys.filterAll.tr(), tag),
                      for (final t in tags) _tagChip(t, t, tag),
                    ],
                  ),
                const SizedBox(height: 8),
                if (items.isEmpty) const CommonEmptyData(),
                for (final snippet in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SnippetCard(snippet, actions: _actions(snippet)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tagChip(String? value, String label, String? selected) => ChoiceChip(
        label: Text(label),
        selected: selected == value,
        onSelected: (_) => setState(() => _tag = value),
      );

  List<Widget> _actions(Snippet snippet) => [
        IconButton(
          tooltip: snippet.pinned
              ? LocaleKeys.snippetUnpin.tr()
              : LocaleKeys.snippetPin.tr(),
          icon: Icon(
              snippet.pinned ? Icons.push_pin : Icons.push_pin_outlined),
          onPressed: () => ref
              .read(snippetsProvider.notifier)
              .save(snippet.copyWith(pinned: !snippet.pinned)),
        ),
        IconButton(
          tooltip: LocaleKeys.edit.tr(),
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => editSnippet(context, ref, snippet),
        ),
        IconButton(
          tooltip: LocaleKeys.delete.tr(),
          icon: Icon(Icons.delete_outline, color: context.skin.bad),
          onPressed: () =>
              ref.read(snippetsProvider.notifier).remove(snippet.id),
        ),
      ];
}
