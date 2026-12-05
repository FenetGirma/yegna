import 'package:flutter/material.dart';

import '../../content/recipes.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../kitchen/dish_art.dart';
import '../kitchen/kitchen_style.dart';

/// One Tarik Kitchen recipe: the dish, time / servings / level / rating,
/// ingredients you can tick off, and numbered steps. Nothing is saved.
class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final Set<int> _ticked = {};

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final r = widget.recipe;

    return Theme(
      data: kitchenTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: Kitchen.paper,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // The dish on its coloured tile, with a round back button.
            ColoredBox(
              color: r.art.background,
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                      child: Center(
                        child: SizedBox(
                          height: 240,
                          child: DishArtView(art: r.art, seed: r.id),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: 8,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Kitchen.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name.of(lang), style: kitchenSerif(28)),
                  const SizedBox(height: 6),
                  Text(
                    r.blurb.of(lang),
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.45,
                      color: Kitchen.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Facts(recipe: r),
                  const SizedBox(height: 26),
                  Text(s[K.ingredients], style: kitchenSerif(21)),
                  const SizedBox(height: 10),
                  for (final (i, item) in r.ingredients.indexed)
                    _Ingredient(
                      text: item.of(lang),
                      ticked: _ticked.contains(i),
                      onTap: () => setState(
                        () => _ticked.contains(i)
                            ? _ticked.remove(i)
                            : _ticked.add(i),
                      ),
                    ),
                  const SizedBox(height: 22),
                  Text(s[K.steps], style: kitchenSerif(21)),
                  const SizedBox(height: 12),
                  for (final (i, step) in r.steps.indexed) ...[
                    _Step(number: i + 1, text: step.of(lang)),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Time · servings · level · rating, as four small tiles.
class _Facts extends StatelessWidget {
  const _Facts({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget fact(
      IconData icon,
      String text, {
      Color color = Kitchen.terracotta,
    }) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Kitchen.line, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: Kitchen.ink,
              ),
            ),
          ],
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          fact(
            Icons.schedule_rounded,
            s.fmt(K.minutesShort, {'n': recipe.minutes}),
          ),
          const SizedBox(width: 8),
          fact(
            Icons.people_outline_rounded,
            s.fmt(K.servingsN, {'n': recipe.servings}),
          ),
          const SizedBox(width: 8),
          fact(
            Icons.local_fire_department_outlined,
            s[recipe.level == RecipeLevel.easy ? K.recipeEasy : K.recipeMedium],
          ),
          const SizedBox(width: 8),
          fact(
            Icons.star_rounded,
            recipe.rating.toStringAsFixed(1),
            color: Kitchen.turmeric,
          ),
        ],
      ),
    );
  }
}

class _Ingredient extends StatelessWidget {
  const _Ingredient({
    required this.text,
    required this.ticked,
    required this.onTap,
  });

  final String text;
  final bool ticked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ticked ? Kitchen.terracotta : Colors.white,
                border: Border.all(
                  color: ticked ? Kitchen.terracotta : Kitchen.line,
                  width: 2,
                ),
              ),
              child: ticked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: ticked ? Kitchen.muted : Kitchen.ink,
                  decoration: ticked ? TextDecoration.lineThrough : null,
                  decorationColor: Kitchen.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Kitchen.soft,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: Kitchen.terracotta,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15.5,
                height: 1.5,
                color: Kitchen.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
