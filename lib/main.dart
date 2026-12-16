import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/screens/home_screen.dart';
import 'package:to_do_list/screens/welcome_screen.dart';
import 'package:to_do_list/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await TaskStore.load();
  runApp(TaskBlastApp(store: store));
}

class TaskBlastApp extends StatelessWidget {
  const TaskBlastApp({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskBlast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: AppText.family,
        scaffoldBackgroundColor: AppColors.canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.canvas,
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: ListenableBuilder(
        listenable: store,
        builder: (context, _) => store.onboardingComplete
            ? AppShell(store: store)
            : WelcomeScreen(store: store),
      ),
    );
  }
}
