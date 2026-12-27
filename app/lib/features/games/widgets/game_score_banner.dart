import 'package:material_ui/material_ui.dart';

class GameScoreBanner extends StatelessWidget {
  const GameScoreBanner({
    super.key,
    required this.score,
    this.best,
    this.trailing,
    this.dark = false,
  });

  final int score;
  final int? best;
  final String? trailing;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : const Color(0xFF17202A);
    final secondary = dark ? const Color(0xFFBFD7D2) : const Color(0xFF60706E);

    final label = trailing == null
        ? 'Score $score${best == null ? '' : ', best $best'}'
        : 'Score $score${best == null ? '' : ', best $best'}, $trailing';
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: dark
              ? const Color(0xCC10212B)
              : const Color(0xFFF7F2E8).withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score',
              style: TextStyle(
                color: foreground,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (best != null) ...[
              const SizedBox(width: 8),
              Text(
                'Best $best',
                style: TextStyle(
                  color: secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: 8),
              Text(
                trailing!,
                style: TextStyle(
                  color: secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
