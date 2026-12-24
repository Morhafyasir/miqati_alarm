import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionStatusSummary {
  const PermissionStatusSummary({
    required this.notificationsGranted,
    required this.exactAlarmGranted,
    required this.batteryOptimizationIgnored,
  });

  final bool notificationsGranted;
  final bool exactAlarmGranted;
  final bool batteryOptimizationIgnored;

  bool get allReady =>
      notificationsGranted && exactAlarmGranted && batteryOptimizationIgnored;
}

class PermissionService {
  Future<PermissionStatusSummary> checkAll() async {
    if (kIsWeb) {
      return const PermissionStatusSummary(
        notificationsGranted: true,
        exactAlarmGranted: true,
        batteryOptimizationIgnored: true,
      );
    }

    final notifications = await Permission.notification.isGranted;

    if (!Platform.isAndroid) {
      return PermissionStatusSummary(
        notificationsGranted: notifications,
        exactAlarmGranted: true,
        batteryOptimizationIgnored: true,
      );
    }

    final exactAlarm = await Permission.scheduleExactAlarm.isGranted;
    final batteryIgnored =
        await Permission.ignoreBatteryOptimizations.isGranted;

    return PermissionStatusSummary(
      notificationsGranted: notifications,
      exactAlarmGranted: exactAlarm,
      batteryOptimizationIgnored: batteryIgnored,
    );
  }

  Future<PermissionStatusSummary> requestEssentialPermissions() async {
    if (kIsWeb) return checkAll();

    await Permission.notification.request();

    if (Platform.isAndroid) {
      final exact = await Permission.scheduleExactAlarm.status;
      if (!exact.isGranted) {
        await Permission.scheduleExactAlarm.request();
      }
      final battery = await Permission.ignoreBatteryOptimizations.status;
      if (!battery.isGranted) {
        await Permission.ignoreBatteryOptimizations.request();
      }
    }

    return checkAll();
  }

  Future<bool> openSystemSettings() => openAppSettings();
}
