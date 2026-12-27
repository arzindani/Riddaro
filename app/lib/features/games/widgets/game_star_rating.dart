import 'package:material_ui/material_ui.dart';

class GameStarRating extends StatelessWidget {
  const GameStarRating({super.key, required this.stars, this.trailing});

  final int stars;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final rating = List.filled(stars.clamp(0, 3), '★').join();
    return Semantics(
      label:
          '${stars.clamp(0, 3)} out of 3 stars${trailing == null ? '' : ', $trailing'}',
      excludeSemantics: true,
      child: Text(
        trailing == null ? rating : '$rating  •  $trailing',
        style: const TextStyle(
          color: Color(0xFF17202A),
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
