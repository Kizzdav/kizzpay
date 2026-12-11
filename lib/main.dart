import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:sign_in/screens/signin_screen.dart';
import 'package:sign_in/utils/app_colors.dart';
import 'package:sign_in/utils/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await ThemeController.load();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          // New key = the whole app rebuilds, so every screen picks up the new colours.
          debugShowCheckedModeBanner: false,
          title: 'KizzPay',
          themeMode: mode,
          theme: ThemeData(primarySwatch: Colors.blue),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: kBlue,
              brightness: Brightness.dark,
            ),
          ),
          home: const SigninScreen(),
        );
      },
    );
  }
}