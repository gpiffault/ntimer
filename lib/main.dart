import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'l10n/app_localizations.dart';
import 'screens/setup_screen.dart';
import 'services/notification_service.dart';
import 'services/persistence_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.backgroundBottom,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const NTimerApp());

  unawaited(_initAndRescheduleReminders());
}

Future<void> _initAndRescheduleReminders() async {
  final notificationService = NotificationService();
  await notificationService.init();

  final persistenceService = PersistenceService();
  final reminders = await persistenceService.loadReminders();
  await notificationService.rescheduleAllReminders(reminders);
}

class NTimerApp extends StatelessWidget {
  const NTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTimer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SetupScreen(),
    );
  }
}
