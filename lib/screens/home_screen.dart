import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';

class HomeScreen extends StatefulWidget {
  final Api api;
  const HomeScreen({super.key, required this.api});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final token = await widget.api.authStore.getToken();
    if (token == null) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, "/login");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Piano Ear Trainer"),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, "/settings"),
            icon: const Icon(Icons.settings),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.line),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.card,
                    AppTheme.card2.withAlpha(217),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    height: 54,
                    width: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [AppTheme.accent, AppTheme.accent2],
                      ),
                    ),
                    child: const Icon(Icons.piano, size: 28),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Train your ear 🎧",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Listen to a melody, watch the keys glow, then repeat it on the piano.",
                          style: TextStyle(
                            color: AppTheme.subtext,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            GradientButton(
              onPressed: () => Navigator.pushNamed(context, "/training"),
              child: const Text(
                "Start Training",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),

            const SizedBox(height: 14),

            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, "/progress"),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: const BorderSide(color: AppTheme.line),
              ),
              icon: const Icon(Icons.insights),
              label: const Text(
                "View Progress",
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: AppTheme.card2,
                border: Border.all(color: AppTheme.line),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb, color: AppTheme.accent2),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Tip: Focus on the distance between notes (interval), not just note names.",
                      style: TextStyle(color: AppTheme.subtext),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
