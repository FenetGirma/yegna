import 'package:flutter/material.dart';

import '../../content/recipes.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../theme.dart';

/// Tarik Kitchen's own look: warm paper, terracotta and turmeric. It never
/// borrows the ECHO plum, so the disguise doesn't share a colour with the
/// real app.
abstract final class Kitchen {
  static const terracotta = Color(0xFFB5541C);
  static const turmeric = Color(0xFFE2A33B);
  static const paper = Color(0xFFFFFAF3);
  static const ink = Color(0xFF3B2A20);
  static const muted = Color(0xFF7A6A5E);
  static const line = Color(0xFFF0E4D6);
  static const soft = Color(0xFFFCEBD9);
}

TextStyle kitchenSerif(double size, {Color color = Kitchen.ink}) => TextStyle(
  fontFamily: EchoFonts.display,
  fontFamilyFallback: EchoFonts.fallback,
  fontSize: size,
  height: 1.2,
  fontWeight: FontWeight.w600,
  color: color,
);

/// The app theme with kitchen colours (search box, selection, ripples).
ThemeData kitchenTheme(ThemeData base) => base.copyWith(
  colorScheme: base.colorScheme.copyWith(
    primary: Kitchen.terracotta,
    secondary: Kitchen.turmeric,
  ),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: Kitchen.terracotta,
    selectionColor: Kitchen.soft,
    selectionHandleColor: Kitchen.terracotta,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    hintStyle: const TextStyle(color: Kitchen.muted, fontSize: 15.5),
    prefixIconColor: Kitchen.muted,
    suffixIconColor: Kitchen.muted,
    contentPadding: const EdgeInsets.symmetric(vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Kitchen.line, width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Kitchen.line, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Kitchen.terracotta, width: 1.5),
    ),
  ),
);

/// "⏱ 35 min · ★ 4.8" (and servings, on the bigger cards).
class RecipeMeta extends StatelessWidget {
  const RecipeMeta({
    super.key,
    required this.recipe,
    this.compact = false,
    this.showServings = false,
  });

  final Recipe recipe;
  final bool compact;
  final bool showServings;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final size = compact ? 13.0 : 14.0;
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: Kitchen.muted,
    );
    Widget item(IconData icon, String text, {Color color = Kitchen.muted}) =>
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: size + 3, color: color),
            const SizedBox(width: 4),
            Text(text, style: style),
          ],
        );
    final gap = SizedBox(width: compact ? 10 : 14);
    return Wrap(
      spacing: 0,
      runSpacing: 4,
      children: [
        item(
          Icons.schedule_rounded,
          s.fmt(K.minutesShort, {'n': recipe.minutes}),
        ),
        gap,
        if (showServings) ...[
          item(
            Icons.people_outline_rounded,
            s.fmt(K.servingsN, {'n': recipe.servings}),
          ),
          gap,
        ],
        item(
          Icons.star_rounded,
          recipe.rating.toStringAsFixed(1),
          color: Kitchen.turmeric,
        ),
      ],
    );
  }
}
