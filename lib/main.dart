import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/di/injector.dart';
import 'core/error/error_reporter.dart';
import 'firebase_options.dart';
import 'services/purchases_service.dart';
import 'services/notification_service.dart';

void main() {
  // Flutter framework errors, platform/async errors, and anything escaping
  // this zone entirely all funnel through ErrorReporter, which forwards to
  // Crashlytics — every error in the app is captured through one sink.
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
      ]);
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await setupInjector();
      await sl<NotificationService>().initialize();
      await sl<PurchasesService>().configure();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        ErrorReporter.capture(
          details.exception,
          details.stack ?? StackTrace.current,
          context: 'FlutterError',
          fatal: true,
        );
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        ErrorReporter.capture(
          error,
          stack,
          context: 'PlatformDispatcher',
          fatal: true,
        );
        return true;
      };

      runApp(const QuizmeetApp());
    },
    (error, stack) => ErrorReporter.capture(
      error,
      stack,
      context: 'runZonedGuarded',
      fatal: true,
    ),
  );
}
