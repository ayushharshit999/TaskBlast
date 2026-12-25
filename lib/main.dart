import 'dart:async';

import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/screens/home_screen.dart';
import 'package:to_do_list/screens/welcome_screen.dart';
import 'package:to_do_list/services/ad_service.dart';
import 'package:to_do_list/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(AdService.initialize());
  final store = await TaskStore.load();
  runApp(TaskBlastApp(store: store));
}

class TaskBlastApp extends StatelessWidget {
  const TaskBlastApp({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final palette = AppThemePalette.forId(store.activeThemeId);
        return MaterialApp(
          title: 'TaskBlast',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: palette.isDark ? Brightness.dark : Brightness.light,
            fontFamily: AppText.family,
            scaffoldBackgroundColor: palette.canvas,
            colorScheme: ColorScheme.fromSeed(
              seedColor: palette.primary,
              brightness: palette.isDark ? Brightness.dark : Brightness.light,
              surface: palette.canvas,
            ),
            snackBarTheme: const SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
            ),
            extensions: [palette],
          ),
          home: store.onboardingComplete
              ? AppShell(store: store)
              : WelcomeScreen(store: store),
        );
      },
    );
  }
}
