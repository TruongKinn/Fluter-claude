import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../model/monitor_target.dart';
import '../repository/monitor_repository.dart';

/// Periodic checks while the app is closed. Android only for now.
class MonitorBackground {
  static const _task = 'monitor_check';
  static const _enabledKey = 'monitor_alerts_key';

  static Future<bool> isEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_enabledKey) ?? false;

  /// Returns whether alerts are on afterwards.
  static Future<bool> setEnabled(bool enabled) async {
    if (enabled && !await Permission.notification.request().isGranted) {
      return false;
    }
    if (enabled) {
      await Workmanager().registerPeriodicTask(
        _task,
        _task,
        frequency: const Duration(minutes: 30),
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } else {
      await Workmanager().cancelByUniqueName(_task);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    return enabled;
  }

  /// Checks every target and notifies about the ones that started failing.
  static Future<void> run() async {
    final repository = MonitorRepository();
    await repository.reload();
    final notifications = FlutterLocalNotificationsPlugin();
    await notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    for (final target in await repository.load()) {
      final previous = (await repository.loadRecord(target.id)).status;
      final check = await repository.check(target);
      await repository.record(target.id, check);
      if (check.status != MonitorStatus.down ||
          previous == MonitorStatus.down) {
        continue;
      }
      await notifications.show(
        id: target.id.hashCode & 0x7fffffff,
        title: 'DevDeck',
        body: '${target.address}: failing',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'monitor',
            'Project alerts',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    }
  }
}

@pragma('vm:entry-point')
void monitorCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    DartPluginRegistrant.ensureInitialized();
    await MonitorBackground.run();
    return true;
  });
}
