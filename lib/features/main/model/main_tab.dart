import 'package:flutter/material.dart';
import 'package:ming_cute_icons/ming_cute_icons.dart';

import '../../../generated/locale_keys.g.dart';

enum MainTab {
  hero(MingCuteIcons.mgc_lightning_fill, LocaleKeys.menuHero),
  monitor(Icons.monitor_heart_outlined, LocaleKeys.menuMonitor),
  study(Icons.school_outlined, LocaleKeys.menuStudy),
  snippets(Icons.code, LocaleKeys.menuSnippets),
  setting(MingCuteIcons.mgc_user_3_fill, LocaleKeys.menuSetting);

  const MainTab(this.iconData, this.labelKey);

  final IconData iconData;
  final String labelKey;
}
