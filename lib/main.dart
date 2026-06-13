import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'providers/preferences_provider.dart';
import 'router/app_router.dart';
import 'services/notification_service.dart';
import 'services/foreground_task_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar — cream background shows through
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.bgCream,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialise services
  await NotificationService.instance.initialise();
  ForegroundSessionService.init();

  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const MantraCountApp(),
    ),
  );
}

class MantraCountApp extends ConsumerWidget {
  const MantraCountApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // Wrap with WithForegroundTask so the foreground service task handler
    // receives lifecycle events when the app is backgrounded.
    return WithForegroundTask(
      child: MaterialApp.router(
        title: 'Vani',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
  }
}
