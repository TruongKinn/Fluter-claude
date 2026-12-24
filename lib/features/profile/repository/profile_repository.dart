import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../constants/constants.dart';
import '../../../environment/env.dart';
import '../../../features/profile/model/profile.dart';
import '../../../main.dart';
import '../../../utils/utils.dart';
import '../../premium/model/premium_info.dart';

part 'profile_repository.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepository();
}

class ProfileRepository {
  const ProfileRepository();

  /// The profile is stored on the device; premium status comes from RevenueCat.
  Future<Profile?> get() async {
    final prefs = await SharedPreferences.getInstance();
    final profileStr = prefs.getString(Constants.profileKey);
    var profile = profileStr == null
        ? const Profile()
        : Profile.fromJson(jsonDecode(profileStr));

    final currentId = supabase.auth.currentUser?.id;
    if (currentId != null) {
      try {
        final data = await supabase
            .from(Constants.supabaseProfileTable)
            .select()
            .eq('id', currentId)
            .maybeSingle();
        if (data != null) profile = Profile.fromJson(data);
      } catch (e) {
        // Offline or table missing: keep the copy on the device.
        debugPrint('${Constants.tag} [ProfileRepository.get] $e');
      }
    }
    if (!Env.hasRevenueCat) return profile;

    try {
      final userId = supabase.auth.currentUser?.id;
      final customerInfo = userId == null
          ? await Purchases.getCustomerInfo()
          : (await Purchases.logIn(userId)).customerInfo;
      final premiumInfo =
          _extractPremiumInfo(customerInfo.entitlements.active);
      await setIsPremiumUser(premiumInfo.isPremium);
      profile = profile.copyWith(
        expiryDatePremium: premiumInfo.expiryDate,
        isLifetimePremium: premiumInfo.isLifetime,
      );
    } on PlatformException catch (e) {
      debugPrint('${Constants.tag} [ProfileRepository.get] ${e.message}');
    }
    return profile;
  }

  PremiumInfo _extractPremiumInfo(Map<String, EntitlementInfo> entitlements) {
    final isPremium = entitlements.containsKey(Constants.premium);
    if (!isPremium) {
      return const PremiumInfo(isPremium: false);
    }

    final premiumEntitlement = entitlements[Constants.premium];
    final date = premiumEntitlement?.expirationDate;
    if (date != null) {
      return PremiumInfo(
        isPremium: true,
        expiryDate: DateTime.parse(date),
      );
    } else {
      return const PremiumInfo(
        isPremium: true,
        isLifetime: true,
      );
    }
  }

  Future<void> update(Profile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(Constants.profileKey, jsonEncode(profile.toJson()));

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    // Premium columns are left out: the client must not grant itself premium.
    await supabase.from(Constants.supabaseProfileTable).upsert({
      'id': userId,
      if (profile.email != null) 'email': profile.email,
      if (profile.name != null) 'name': profile.name,
      if (profile.job != null) 'job': profile.job,
      if (profile.avatar != null) 'avatar': profile.avatar,
      if (profile.diamond != null) 'diamond': profile.diamond,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> wasShowOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(Constants.wasShowOnboardingKey) ?? false;
  }

  Future<void> setWasShowOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(Constants.wasShowOnboardingKey, true);
  }

  Future<void> setIsPremiumUser(bool isPremiumUser) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(Constants.isPremiumUserKey, isPremiumUser);
  }

  Future<bool> shouldShowPremium() async {
    final prefs = await SharedPreferences.getInstance();
    final isPremiumUser = prefs.getBool(Constants.isPremiumUserKey) ?? false;
    if (isPremiumUser) return false;

    final day = prefs.getString(Constants.lastDayShowPremiumKey);
    if (day == null) return true;
    return Utils.today().difference(DateTime.parse(day)).inDays >= 1;
  }

  Future<void> setShouldShowPremium() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        Constants.lastDayShowPremiumKey, Utils.today().toIso8601String());
  }
}
