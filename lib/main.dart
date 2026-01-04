import 'package:flutter/material.dart';

import 'services/api.dart';
import 'services/auth_store.dart';
import 'theme/app_theme.dart';

import 'screens/home_screen.dart';
import 'screens/training_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const PianoApp());
}

class PianoApp extends StatelessWidget {
  const PianoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Create ONE shared AuthStore instance
    final auth = AuthStore();

    // ✅ Pass it into Api
    final api = Api(auth, baseUrl: "http://localhost:8081");

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Piano Ear Trainer",
      theme: AppTheme.darkTheme,

      // ✅ Start at login
      initialRoute: "/login",

      routes: {
        "/login": (_) => LoginScreen(api: api, auth: auth),

        "/": (_) => HomeScreen(api: api),
        "/training": (_) => TrainingScreen(api: api),
        "/progress": (_) => ProgressScreen(api: api),
        "/settings": (_) => const SettingsScreen(),
      },
    );
  }
}
