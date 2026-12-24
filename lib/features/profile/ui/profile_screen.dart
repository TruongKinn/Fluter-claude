import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../constants/constants.dart';
import '../../../extensions/build_context_extension.dart';
import '../../../extensions/profile_extension.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../routing/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/global_loading.dart';
import '../../authentication/ui/view_model/authentication_view_model.dart';
import '../../common/ui/widgets/app_card.dart';
import '../../common/ui/widgets/common_dialog.dart';
import '../../common/ui/widgets/hero_card.dart';
import '../../monitor/ui/monitor_actions.dart';
import '../../premium/ui/premium_navigation.dart';
import '../model/profile.dart';
import 'view_model/profile_view_model.dart';
import 'widgets/avatar.dart';
import 'widgets/premium_info_button.dart';
import 'widgets/profile_item.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  var _isLogin = false;
  var _version = '';

  @override
  void initState() {
    super.initState();
    _checkIsLogin();
    _getPackageInfo();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild on language change.
    context.locale;
    final profile =
        ref.watch(profileViewModelProvider.select((it) => it.value?.profile));
    final dangerousColor =
        context.isDarkMode ? AppColors.rambutan80 : AppColors.rambutan100;
    return Scaffold(
      backgroundColor: context.secondaryBackgroundColor,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 16,
          16,
          120,
        ),
        children: [
          AppCard(
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: FittedBox(child: Avatar(url: profile?.avatar)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.name ?? Constants.defaultName,
                        style: AppTheme.title18,
                      ),
                      if (_isLogin)
                        Text(profile?.email ?? '', style: AppTheme.body14),
                      Text(
                        _isLogin
                            ? LocaleKeys.profileSynced.tr()
                            : LocaleKeys.profileGuest.tr(),
                        style: AppTheme.body12.copyWith(
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (profile.isPremium)
            Center(
              child: PremiumInfoButton(
                expiryDate: profile?.expiryDatePremium,
              ),
            )
          else
            HeroCard(
              onTap: _upgrade,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.profileUpgrade.tr(),
                    style: AppTheme.title18,
                  ),
                  Text(
                    LocaleKeys.profileUpgradeDescription.tr(),
                    style: AppTheme.body12,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              LocaleKeys.general.tr(),
              style: AppTheme.title20,
            ),
          ),
          const SizedBox(height: 8),
          if (_isLogin)
            ProfileItem(
              icon: HugeIcons.strokeRoundedUser,
              text: LocaleKeys.accountInformation.tr(),
              isFirst: true,
              onTap: () => context.push(
                Routes.accountInformation,
                extra: profile ?? Profile(),
              ),
            )
          else
            ProfileItem(
              icon: HugeIcons.strokeRoundedLogin01,
              text: LocaleKeys.signIn.tr(),
              isFirst: true,
              onTap: () => context.go(Routes.welcome),
            ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedIdea,
            text: LocaleKeys.appearances.tr(),
            onTap: () => context.push(Routes.appearances),
          ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedCoinsSwap,
            text: LocaleKeys.language.tr(),
            onTap: () => context.push(Routes.languages),
          ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedKey01,
            text: LocaleKeys.monitorToken.tr(),
            isLast: true,
            onTap: () => editGitHubToken(context, ref),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              LocaleKeys.preferences.tr(),
              style: AppTheme.title20,
            ),
          ),
          const SizedBox(height: 8),
          ProfileItem(
            icon: HugeIcons.strokeRoundedNews,
            text: LocaleKeys.termsOfService.tr(),
            isFirst: true,
            onTap: () => context.tryLaunchUrl(Constants.termsOfService),
          ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedShield01,
            text: LocaleKeys.privacyPolicy.tr(),
            onTap: () => context.tryLaunchUrl(Constants.privacyPolicy),
          ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedUserMultiple,
            text: LocaleKeys.aboutUs.tr(),
            onTap: () => context.tryLaunchUrl(Constants.aboutUs),
          ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedStar,
            text: LocaleKeys.rateUs.tr(),
            onTap: () => context.tryLaunchUrl(
                (defaultTargetPlatform == TargetPlatform.iOS) ? Constants.appStore : Constants.playStore),
          ),
          ProfileItem(
            icon: HugeIcons.strokeRoundedSettingError04,
            text: LocaleKeys.reportAProblem.tr(),
            isLast: true,
            onTap: () => context.tryLaunchUrl(Constants.reportProblem),
          ),
          const SizedBox(height: 24),
          if (_isLogin)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    LocaleKeys.dangerousZone.tr(),
                    style: AppTheme.title20,
                  ),
                ),
                const SizedBox(height: 8),
                ProfileItem(
                  icon: HugeIcons.strokeRoundedLogout01,
                  text: LocaleKeys.logOut.tr(),
                  textColor: dangerousColor,
                  isFirst: true,
                  onTap: () => _signOut(context),
                ),
                ProfileItem(
                  icon: HugeIcons.strokeRoundedDelete01,
                  text: LocaleKeys.deleteAccount.tr(),
                  textColor: dangerousColor,
                  isLast: true,
                  onTap: () => _deleteAccount(context),
                ),
                const SizedBox(height: 24),
              ],
            ),
          Center(
            child: Text(
              'Version $_version',
              style: AppTheme.body12,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _upgrade() async {
    await context.push(Routes.premium);
    if (!mounted) return;
    final next = PremiumNavigation.pickAfterPremiumClose();
    if (next != null) {
      await PremiumNavigation.open(context, screen: next);
    }
  }

  void _checkIsLogin() async {
    _isLogin =
        await ref.read(authenticationViewModelProvider.notifier).isLogin();
    setState(() {});
  }

  void _getPackageInfo() {
    PackageInfo.fromPlatform().then((info) {
      setState(() {
        _version = info.version;
      });
    }).catchError((error) {
      debugPrint(
          '${Constants.tag} [_ProfileScreenState._getPackageInfo] Error: $error');
    });
  }

  void _signOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => CommonDialog(
        title: LocaleKeys.logOutTitle.tr(),
        content: LocaleKeys.logOutMessage.tr(),
        primaryButtonLabel: LocaleKeys.logOut.tr(),
        primaryButtonBackground: AppColors.rambutan100,
        secondaryButtonLabel: LocaleKeys.cancel.tr(),
        primaryButtonAction: () async {
          try {
            Global.showLoading(context);
            await ref.read(profileViewModelProvider.notifier).signOut();
          } on AuthException catch (error) {
            if (context.mounted) {
              context.showErrorSnackBar(error.message);
            }
          } catch (error) {
            if (context.mounted) {
              context
                  .showErrorSnackBar(LocaleKeys.unexpectedErrorOccurred.tr());
            }
          } finally {
            if (context.mounted) {
              Global.hideLoading();
              context.pushReplacement(Routes.welcome);
            }
          }
        },
      ),
    );
  }

  void _deleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => CommonDialog(
        title: LocaleKeys.deleteAccountTitle.tr(),
        content: LocaleKeys.deleteAccountMessage.tr(),
        primaryButtonLabel: LocaleKeys.deleteAccount.tr(),
        primaryButtonBackground: AppColors.rambutan100,
        secondaryButtonLabel: LocaleKeys.cancel.tr(),
        primaryButtonAction: () async {
          try {
            Global.showLoading(context);
            await ref.read(profileViewModelProvider.notifier).signOut();
          } on AuthException catch (error) {
            if (context.mounted) {
              context.showErrorSnackBar(error.message);
            }
          } catch (error) {
            if (context.mounted) {
              context
                  .showErrorSnackBar(LocaleKeys.unexpectedErrorOccurred.tr());
            }
          } finally {
            if (context.mounted) {
              Global.hideLoading();
              context.pushReplacement(Routes.welcome);
            }
          }
        },
      ),
    );
  }
}
