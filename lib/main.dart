
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';

import 'constants/constants.dart';
import 'environment/env.dart';
import 'extensions/profile_extension.dart';
import 'features/common/ui/providers/app_palette_provider.dart';
import 'features/common/ui/providers/app_theme_mode_provider.dart';
import 'features/common/ui/widgets/offline_container.dart';
import 'features/monitor/background/monitor_background.dart';
import 'features/profile/ui/view_model/profile_view_model.dart';
import 'routing/router.dart';
import 'theme/app_palette.dart';
import 'theme/app_themes.dart';
import 'utils/provider_observer.dart';

Future<void> initPlatformState() async {
  try {
    await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.error);

    final configuration = PurchasesConfiguration(
      (defaultTargetPlatform == TargetPlatform.iOS) ? Env.revenueCatAppStore : Env.revenueCatPlayStore,
    );
    await Purchases.configure(configuration);
  } on PlatformException catch (e) {
    debugPrint('${Constants.tag} [initPlatformState] Error: ${e.message}');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// Firebase
  // await Firebase.initializeApp(
  //     // options: DefaultFirebaseOptions.currentPlatform,
  //     );
  // await FirebaseAnalytics.instance.logAppOpen();
  // FlutterError.onError = (errorDetails) {
  //   FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  // };
  // PlatformDispatcher.instance.onError = (error, stack) {
  //   FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  //   return true;
  // };

  /// Supabase
  await Supabase.initialize(
    // Without keys the app still runs in guest mode.
    url: Env.hasSupabase ? Env.supabaseUrl : 'https://not-configured.invalid',
    anonKey: Env.hasSupabase ? Env.supabaseAnonKey : 'not-configured',
  );

  /// Mobile ads
  // MobileAds.instance.initialize();

  if ((!kIsWeb && defaultTargetPlatform == TargetPlatform.android)) {
    await Workmanager().initialize(monitorCallbackDispatcher);
  }

  /// RevenueCat
  if (Env.hasRevenueCat) await initPlatformState();

  /// Localization
  await EasyLocalization.ensureInitialized();

  /// Google Font
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });

  runApp(
    ProviderScope(
      observers: [AppObserver()],
      retry: (_, __) => null,
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('vi')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        useOnlyLangCode: true,
        child: const MainApp(),
      ),
    ),
  );
}

final supabase = Supabase.instance.client;

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appThemeModeProvider);

    final paletteId = ref.watch(appPaletteProvider).value;
    ref.listen(profileViewModelProvider, (_, next) {
      if (next.value?.profile.isPremium == true) {
        ref.read(appPaletteProvider.notifier).applyWanted();
      }
    });
    // The profile is only needed to check that a premium theme is still paid.
    bool? isPremium;
    if (paletteById(paletteId).isPremium) {
      final profile = ref.watch(profileViewModelProvider);
      if (profile.hasValue) isPremium = profile.value?.profile.isPremium;
    }
    final palette = effectivePalette(paletteId, isPremium: isPremium);

    return MaterialApp.router(
      theme: buildAppTheme(palette, Brightness.light),
      darkTheme: buildAppTheme(palette, Brightness.dark),
      themeMode: themeMode.value,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return OfflineContainer(child: child);
      },
    );
  }
}
