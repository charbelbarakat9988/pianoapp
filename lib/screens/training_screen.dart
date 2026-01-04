import 'package:flutter/material.dart';
import '../services/api.dart';
import '../models/question.dart';
import '../widgets/mini_piano.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';

class TrainingScreen extends StatefulWidget {
  final Api api;
  const TrainingScreen({super.key, required this.api});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final audio = AudioService();

  String type = 'interval';
  int difficulty = 1;

  Question? q;
  List<int> selected = [];
  List<int> promptHighlight = [];
  String feedback = '';
  bool loading = false;
  bool playingPrompt = false;

  static const int defaultDelayMs = 450;

  Future<void> loadNext() async {
    setState(() {
      loading = true;
      feedback = '';
      selected = [];
      promptHighlight = [];
    });

    try {
      final data =
          await widget.api.get('/quiz/next?type=$type&difficulty=$difficulty');
      q = Question.fromJson(data['question']);
      setState(() {});
    } catch (e) {
      final msg = e.toString();
      setState(() => feedback = msg);

      if (mounted) {
        if (msg.contains('401') || msg.toLowerCase().contains('unauthor')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Unauthorized. Please login to access quizzes.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to load question: $msg')),
          );
        }
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> submit() async {
    if (q == null) return;
    setState(() => loading = true);

    try {
      final res = await widget.api.post('/quiz/submit', {
        'questionId': q!.id,
        'userAnswerNotes': selected,
        'responseTimeMs': 0
      });

      setState(() {
        final correctCount = res['correctCount'] ?? 0;
        final total = res['total'] ?? 5;
        feedback = "✅ $correctCount / $total correct";
      });
    } catch (e) {
      setState(() => feedback = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> playPrompt() async {
    if (q == null || playingPrompt) return;

    try {
      setState(() {
        playingPrompt = true;
        feedback = '';
        promptHighlight = [];
        selected = [];
      });

      final notes = (q!.prompt['notes'] as List).cast<int>();

      for (final midi in notes) {
        setState(() => promptHighlight = [midi]);

        // ✅ important for Flutter Web repaint
        await Future.delayed(const Duration(milliseconds: 16));

        await audio.playMidi(midi);
        await Future.delayed(const Duration(milliseconds: defaultDelayMs));
      }

      setState(() => promptHighlight = []);
    } catch (e) {
      setState(() => feedback = "Play prompt failed: $e");
    } finally {
      setState(() => playingPrompt = false);
    }
  }

  void tapKey(int midi) {
  if (playingPrompt) return;

  audio.playMidi(midi);

  setState(() {
    // ✅ allow duplicates + preserve order
    selected.add(midi);

    // ✅ keep only last 5 notes
    if (selected.length > 5) {
      selected.removeAt(0);
    }
  });
}


  @override
  void initState() {
    super.initState();
    loadNext();
  }

  @override
  void dispose() {
    audio.dispose();
    super.dispose();
  }

  Widget modePill(String value, String label) {
    final isActive = type == value;
    return GestureDetector(
      onTap: () {
        if (loading || playingPrompt) return;
        setState(() => type = value);
        loadNext();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isActive ? AppTheme.accent.withAlpha(64) : AppTheme.card2,
          border: Border.all(
            color: isActive ? AppTheme.accent : AppTheme.line,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isActive ? AppTheme.text : AppTheme.subtext,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabled = loading || playingPrompt;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Training"),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, "/progress"),
            icon: const Icon(Icons.insights),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Header card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Listen → Watch → Repeat",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Press play to hear the melody and watch the keys glow.",
                        style: TextStyle(color: AppTheme.subtext),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          modePill("interval", "Intervals"),
                          const SizedBox(width: 10),
                          modePill("chord", "Chords"),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ✅ Play prompt button
              GradientButton(
                onPressed: disabled || q == null ? null : playPrompt,
                loading: playingPrompt,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow),
                    const SizedBox(width: 8),
                    Text(
                      playingPrompt ? "Playing..." : "Play Prompt",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 14),

              if (q != null)
                Text(
                  "Category: ${q!.category}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.subtext,
                  ),
                ),

              const SizedBox(height: 12),

              // ✅ Piano
              MiniPiano(
                selected: selected,
                highlight: promptHighlight,
                onTapKey: tapKey,
              ),

              const SizedBox(height: 12),

              // ✅ Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: disabled
                          ? null
                          : () => setState(() => selected.clear()),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: const BorderSide(color: AppTheme.line),
                      ),
                      child: const Text("Clear"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: disabled ? null : submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text("Submit"),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ✅ Feedback
              if (feedback.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: feedback.contains("✅")
                        ? AppTheme.good.withAlpha(51)
                        : AppTheme.bad.withAlpha(51),
                    border: Border.all(
                      color: feedback.contains("✅")
                          ? AppTheme.good
                          : AppTheme.bad,
                    ),
                  ),
                  child: Text(
                    feedback,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),

              const SizedBox(height: 20),

              // ✅ Next button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: disabled ? null : loadNext,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    side: const BorderSide(color: AppTheme.line),
                  ),
                  icon: const Icon(Icons.skip_next),
                  label: const Text("Next Question"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
