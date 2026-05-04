import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:workmanager/workmanager.dart';
import 'common/app_colors.dart';
import 'common/app_strings.dart';
import 'config/constants.dart';
import 'core/utils/notification_service.dart';
import 'pages/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService().initialize();

  if (!kIsWeb) {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);

    // Cancel any existing task first to avoid duplicates
    await Workmanager().cancelByUniqueName("geoFencePeriodicCheck");

    // Re-register fresh every app launch
    await Workmanager().registerPeriodicTask(
      "geoFencePeriodicCheck",
      "geoFenceCheck",
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingWorkPolicy.replace, // replaces if already exists
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
    );
  }

  runApp(const MyApp());
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await NotificationService().initialize();
    try {
      print("Background task started: $task");
      if (task == "geoFenceCheck") {
        await checkDistanceAndCheckout();
      }
      print("Background task completed: $task");
      return Future.value(true);
    } catch (e) {
      print("Background task error: $e");
      return Future.value(false);
    }
  });
}

Future<void> checkDistanceAndCheckout() async {
  const double officeLat = AppConstants.officeLat;
  const double officeLng = AppConstants.officeLng;
  const double allowedRadius = AppConstants.allowedRadius;

  try {
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      position = await Geolocator.getLastKnownPosition();
    }

    if (position == null) {
      print("No position available");
      return;
    }

    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      officeLat,
      officeLng,
    );

    final currentlyInOffice = distance <= allowedRadius;
    print("Distance from office: ${distance.toStringAsFixed(2)}m");
    print("Currently in office: $currentlyInOffice");

    if (currentlyInOffice) {
      print("Auto check-in triggered");
      await NotificationService().showNotification(
        "Check-In",
        "You are inside office radius",
      );
    } else {
      await NotificationService().showNotification(
        "Check-Out",
        "You are outside office radius",
      );
      print("Auto check-out triggered");
    }
  } catch (e) {
    print("Error in geofence check: $e");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primaryColor: AppColors.primary),
      home: const SplashScreen(),
    );
  }
}