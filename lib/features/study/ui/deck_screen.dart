import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/build_context_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../theme/app_theme.dart';
import '../model/deck.dart';
import 'view_model/study_view_model.dart';

class DeckScreen extends ConsumerStatefulWidget {
  const DeckScreen({super.key, required this.deck});

  final Deck deck;

  @override
  ConsumerState<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends ConsumerState<DeckScreen> {
  int _index = 0;
  bool _showAnswer = false;

  Future<void> _delete(String id) async {
    await ref.read(myCardsProvider.notifier).remove(id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _next({required bool known}) async {
    final deck = widget.deck;
    final id = deck.cardId(_index);
    setState(() {
      _index = (_index + 1) % deck.cards.length;
      _showAnswer = false;
    });
    await ref.read(knownCardsProvider.notifier).mark(id, known: known);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.deck.cards[_index];
    final language = context.locale.languageCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${widget.deck.title} ${_index + 1}/${widget.deck.cards.length}'),
        actions: [
          if (card.id != null)
            IconButton(
              onPressed: () => _delete(card.id!),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Card(
                  child: InkWell(
                    onTap: () => setState(() => _showAnswer = !_showAnswer),
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              _showAnswer
                                  ? LocaleKeys.studyAnswerSide.tr()
                                  : LocaleKeys.studyQuestionSide.tr(),
                              style: AppTheme.title12
                                  .copyWith(color: context.accentColor),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _showAnswer
                                  ? card.answerFor(language)
                                  : card.questionFor(language),
                              style: AppTheme.title20,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(LocaleKeys.studyTapToFlip.tr()),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _next(known: false),
                      child: Text(LocaleKeys.studyAgain.tr()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _next(known: true),
                      child: Text(LocaleKeys.studyKnown.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
