import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../constants/constants.dart';
import '../../../../theme/app_palette.dart';

/// Id of the color theme the user picked.
final appPaletteProvider =
    AsyncNotifierProvider<AppPaletteId, String>(AppPaletteId.new);

class AppPaletteId extends AsyncNotifier<String> {
  /// A premium theme the user tapped before paying.
  String? wanted;

  @override
  Future<String> build() async {
    final prefs = await SharedPreferences.getInstance();
    return paletteById(prefs.getString(Constants.paletteKey)).id;
  }

  Future<void> applyWanted() async {
    final id = wanted;
    if (id != null) await select(id);
  }

  Future<void> select(String id) async {
    wanted = null;
    state = AsyncData(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(Constants.paletteKey, id);
  }
}
