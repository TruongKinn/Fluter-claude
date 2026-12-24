import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../extensions/build_context_extension.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../../theme/app_theme.dart';
import '../../../common/ui/widgets/app_card.dart';
import '../../../common/ui/widgets/copy_text.dart';
import '../../model/snippet.dart';

class SnippetCard extends StatelessWidget {
  const SnippetCard(this.snippet, {super.key, this.actions = const []});

  final Snippet snippet;

  /// Shown after the copy button.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(snippet.title, style: AppTheme.title14)),
              if (snippet.tagList.isNotEmpty)
                Text(
                  '#${snippet.tagList.first}',
                  style: AppTheme.body12
                      .copyWith(color: context.secondaryTextColor),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B0E14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              snippet.code,
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFD7DEEA),
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => copyText(context, snippet.code),
                icon: const Icon(Icons.copy, size: 16),
                label: Text(LocaleKeys.copy.tr()),
              ),
              ...actions,
            ],
          ),
        ],
      ),
    );
  }
}
