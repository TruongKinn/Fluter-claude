import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features/common/ui/widgets/custom_snack_bar.dart';
import '../theme/app_themes.dart';

extension ThemeModeExtension on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  AppSkin get skin => Theme.of(this).extension<AppSkin>()!;

  Color get accentColor => Theme.of(this).colorScheme.primary;

  Color get onAccentColor => Theme.of(this).colorScheme.onPrimary;

  Color get primaryBackgroundColor => skin.colors.bg;

  Color get secondaryBackgroundColor => skin.colors.bg;

  Color get secondaryWidgetColor => skin.colors.card;

  Color get primaryTextColor => skin.colors.fg;

  Color get secondaryTextColor => skin.colors.sub;

  Color get dividerColor => skin.colors.line;

  void showSuccessSnackBar(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this).showSnackBar(
      CustomSnackBar.success(text: text, action: action),
    );
  }

  void showInfoSnackBar(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this).showSnackBar(
      CustomSnackBar.info(text: text, action: action),
    );
  }

  void showWarningSnackBar(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this).showSnackBar(
      CustomSnackBar.warning(text: text, action: action),
    );
  }

  void showErrorSnackBar(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this).showSnackBar(
      CustomSnackBar.error(text: text, action: action),
    );
  }

  void hideKeyboard() {
    FocusScope.of(this).unfocus();
  }

  void tryLaunchUrl(String url) async {
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      if (mounted) {
        showErrorSnackBar('Can not open url: $url');
      }
    }
  }
}
