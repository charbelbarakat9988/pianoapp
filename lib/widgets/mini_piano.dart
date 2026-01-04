import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MiniPiano extends StatelessWidget {
  final List<int> selected;
  final List<int> highlight; // notes being played in prompt
  final void Function(int midi) onTapKey;

  const MiniPiano({
    super.key,
    required this.selected,
    required this.highlight,
    required this.onTapKey,
  });

  @override
  Widget build(BuildContext context) {
    final white = [60, 62, 64, 65, 67, 69, 71];
    final black = [61, 63, 66, 68, 70];
    final blackX = [0.7, 1.7, 3.7, 4.7, 5.7];

    bool isHighlight(int midi) => highlight.contains(midi);
    bool isSelected(int midi) => selected.contains(midi);

    return Container(
      height: 150,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppTheme.card2,
        border: Border.all(color: AppTheme.line),
      ),
      child: Stack(
        children: [
          // ✅ WHITE KEYS
          Row(
            children: white.map((midi) {
              final hl = isHighlight(midi);
              final sel = isSelected(midi);

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTapKey(midi),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                        color: hl
                          ? AppTheme.accent2.withAlpha(230)
                          : sel
                            ? Colors.white.withAlpha(217)
                            : Colors.white,
                      border: Border.all(
                        color: hl ? AppTheme.accent2 : Colors.black12,
                        width: hl ? 2 : 1,
                      ),
                      boxShadow: [
                        if (hl)
                          BoxShadow(
                            color: AppTheme.accent2.withAlpha(128),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // ✅ BLACK KEYS
          Positioned.fill(
            child: LayoutBuilder(
              builder: (_, c) {
                final keyW = c.maxWidth / 7;
                return Stack(
                  children: List.generate(5, (i) {
                    final midi = black[i];
                    final hl = isHighlight(midi);
                    final sel = isSelected(midi);

                    return Positioned(
                      left: blackX[i] * keyW,
                      top: 0,
                      width: keyW * 0.62,
                      height: 92,
                      child: GestureDetector(
                        onTap: () => onTapKey(midi),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: hl
                              ? AppTheme.accent.withAlpha(242)
                              : sel
                                ? Colors.grey.shade700
                                : Colors.black,
                            border: Border.all(
                              color: hl ? AppTheme.accent : Colors.black87,
                              width: hl ? 2 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(102),
                                blurRadius: 10,
                                offset: const Offset(0, 6),
                              ),
                              if (hl)
                                BoxShadow(
                                  color: AppTheme.accent.withAlpha(128),
                                  blurRadius: 18,
                                  spreadRadius: 2,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
