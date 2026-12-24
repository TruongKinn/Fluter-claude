import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../../theme/app_palette.dart';
import '../../../theme/app_theme.dart';
import '../../common/ui/providers/app_palette_provider.dart';
import '../../common/ui/widgets/section_title.dart';
import '/extensions/build_context_extension.dart';
import '/extensions/profile_extension.dart';
import '/features/common/ui/widgets/common_header.dart';
import 'view_model/profile_view_model.dart';
import 'widgets/appearance_item.dart';
import 'widgets/palette_tile.dart';

class AppearancesScreen extends ConsumerWidget {
  const AppearancesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(appPaletteProvider).value;
    final isPremium =
        ref.watch(profileViewModelProvider).value?.profile.isPremium ?? false;
    final shown = effectivePalette(selected, isPremium: isPremium);

    Widget grid(bool premium) => GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.6,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final palette in appPalettes)
              if (palette.isPremium == premium)
                PaletteTile(
                  palette: palette,
                  selected: palette.id == shown.id,
                  locked: premium && !isPremium,
                  onTap: () {
                    final notifier = ref.read(appPaletteProvider.notifier);
                    if (premium && !isPremium) {
                      // Applied as soon as the purchase goes through.
                      notifier.wanted = palette.id;
                      context.push(Routes.premium);
                    } else {
                      notifier.select(palette.id);
                    }
                  },
                ),
          ],
        );

    return Scaffold(
      body: Column(
        children: [
          CommonHeader(header: LocaleKeys.appearances.tr()),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionTitle(LocaleKeys.themeColors.tr()),
                const SizedBox(height: 8),
                grid(false),
                const SizedBox(height: 16),
                SectionTitle('${LocaleKeys.themePremium.tr()} ★'),
                const SizedBox(height: 8),
                grid(true),
                const SizedBox(height: 16),
                Text(LocaleKeys.themeMode.tr(), style: AppTheme.title16),
                const SizedBox(height: 8),
                AppearanceItem(
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedSettings01,
                    color: context.primaryTextColor,
                    size: 20,
                  ),
                  text: LocaleKeys.auto.tr(),
                  value: ThemeMode.system,
                  isFirst: true,
                ),
                AppearanceItem(
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedIdea,
                    color: context.primaryTextColor,
                    size: 20,
                  ),
                  text: LocaleKeys.lightMode.tr(),
                  value: ThemeMode.light,
                ),
                AppearanceItem(
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedMoon02,
                    color: context.primaryTextColor,
                    size: 20,
                  ),
                  text: LocaleKeys.darkMode.tr(),
                  value: ThemeMode.dark,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
