import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../extensions/build_context_extension.dart';
import '../../../../theme/app_palette.dart';
import '../../../../theme/app_theme.dart';
import '../../../common/ui/widgets/hero_card.dart';

class PaletteTile extends StatelessWidget {
  const PaletteTile({
    super.key,
    required this.palette,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.secondaryWidgetColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? context.accentColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: GradientBox(
                colors: palette.hero,
                pattern: palette.pattern,
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    palette.nameKey.tr(),
                    style: AppTheme.title12,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (locked)
                  const Icon(Icons.lock_outline, size: 16)
                else if (selected)
                  Icon(Icons.check, size: 16, color: context.accentColor),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
