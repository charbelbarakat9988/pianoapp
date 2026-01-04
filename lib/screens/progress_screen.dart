import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';

class ProgressScreen extends StatefulWidget {
  final Api api;
  const ProgressScreen({super.key, required this.api});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool loading = true;
  List skills = [];
  List weakest = [];
  List recent = [];
  String err = '';

  double avgRating = 0;
  int totalAttempts = 0;
  int totalCorrect = 0;

  Future<void> load() async {
    setState(() {
      loading = true;
      err = '';
    });

    try {
      final data = await widget.api.get('/progress/summary');

      skills = data['skills'] as List;
      weakest = data['weakest'] as List;
      recent = data['recent'] as List;

      // ✅ Calculate stats
      totalAttempts = recent.length;
      totalCorrect = recent.where((r) => r['is_correct'] == 1).length;

      if (skills.isNotEmpty) {
        avgRating = skills
                .map((s) => (s['rating'] ?? 0).toDouble())
                .reduce((a, b) => a + b) /
            skills.length;
      }

      setState(() {});
    } catch (e) {
      setState(() => err = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  String percent() {
    if (totalAttempts == 0) return "0%";
    return "${((totalCorrect / totalAttempts) * 100).round()}%";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress"),
        actions: [
          IconButton(
            onPressed: load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : err.isNotEmpty
                ? Center(
                    child: Text(
                      err,
                      style: const TextStyle(color: AppTheme.bad),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✅ Top Stat Cards
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: "Accuracy",
                              value: percent(),
                              icon: Icons.check_circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              title: "Avg Rating",
                              value: avgRating.toStringAsFixed(2),
                              icon: Icons.trending_up,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // ✅ Weakest Skills
                      const Text(
                        "Weakest Skills",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),

                      if (weakest.isEmpty)
                        const Text("No data yet.", style: TextStyle(color: AppTheme.subtext))
                      else
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: weakest.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (_, i) {
                              final w = weakest[i] as Map;
                              return Container(
                                width: 220,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppTheme.card2,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppTheme.line),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${w['type']} • ${w['category']}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Rating: ${(w['rating'] ?? 0).toString()}",
                                      style: const TextStyle(color: AppTheme.subtext),
                                    ),
                                    const Spacer(),
                                    const Text(
                                      "Practice more ✨",
                                      style: TextStyle(color: AppTheme.accent2),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 18),

                      // ✅ Recent Attempts
                      const Text(
                        "Recent Attempts",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),

                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.card2,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.line),
                          ),
                          child: ListView.separated(
                            itemCount: recent.length,
                            separatorBuilder: (_, __) =>
                                Divider(color: AppTheme.line.withAlpha(179), height: 1),
                            itemBuilder: (_, i) {
                              final r = recent[i] as Map;
                              final correct = r['is_correct'] == 1;

                              return ListTile(
                                leading: Icon(
                                  correct ? Icons.check_circle : Icons.cancel,
                                  color: correct ? AppTheme.good : AppTheme.bad,
                                ),
                                title: Text(
                                  "${r['type']} • ${r['category']}",
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  "${r['created_at']}",
                                  style: const TextStyle(color: AppTheme.subtext),
                                ),
                                trailing: Text(
                                  correct ? "✅" : "❌",
                                  style: const TextStyle(fontSize: 18),
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    ],
                  ),
      ),
    );
  }
}
