import 'dart:async';

import 'package:flutter/material.dart';

import '../../content/recipes.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../kitchen/dish_art.dart';
import '../kitchen/kitchen_style.dart';
import '../theme.dart';
import 'home_shell.dart';
import 'recipe_screen.dart';

/// MVP 17/20: "Tarik Kitchen", the page Quick exit jumps to. It must pass
/// as an ordinary recipe app to anyone who picks up the phone, so it works
/// like one: search, categories, a recipe of the day, and every recipe
/// opens with ingredients and steps. Nothing here mentions ECHO, and it
/// uses its own warm kitchen colours, never the ECHO plum.
///
/// The way back: press and hold the "Tarik Kitchen" title for 2 seconds.
class TarikKitchenScreen extends StatefulWidget {
  const TarikKitchenScreen({super.key});

  static const holdToReturn = Duration(seconds: 2);

  @override
  State<TarikKitchenScreen> createState() => _TarikKitchenScreenState();
}

class _TarikKitchenScreenState extends State<TarikKitchenScreen> {
  Timer? _hold;
  final _search = TextEditingController();
  RecipeCategory? _category;

  void _startHold() {
    _hold?.cancel();
    _hold = Timer(TarikKitchenScreen.holdToReturn, () {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const HomeShell()),
        (_) => false,
      );
    });
  }

  void _cancelHold() {
    _hold?.cancel();
    _hold = null;
  }

  @override
  void dispose() {
    _cancelHold();
    _search.dispose();
    super.dispose();
  }

  List<Recipe> _matches(String query) {
    final lang = context.session.lang;
    final q = query.trim().toLowerCase();
    return [
      for (final r in kitchenRecipes)
        if ((_category == null || r.categories.contains(_category)) &&
            (q.isEmpty ||
                r.name.of(lang).toLowerCase().contains(q) ||
                r.name.en.toLowerCase().contains(q)))
          r,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final browsing = _category == null && _search.text.trim().isEmpty;
    final featured = recipeOfTheDay;
    final list = browsing
        ? [
            for (final r in kitchenRecipes)
              if (r != featured) r,
          ]
        : _matches(_search.text);

    return Theme(
      data: kitchenTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: Kitchen.paper,
        body: SafeArea(
          child: GestureDetector(
            // Tapping outside the search box closes the keyboard.
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                // Hidden way back: hold the name. Deliberately nothing more
                // for screen readers than the name itself.
                GestureDetector(
                  onTapDown: (_) => _startHold(),
                  onTapUp: (_) => _cancelHold(),
                  onTapCancel: _cancelHold,
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Kitchen.terracotta,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.restaurant_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Tarik Kitchen',
                        style: TextStyle(
                          fontFamily: EchoFonts.display,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Kitchen.terracotta,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s[K.kitchenSubtitle],
                  style: const TextStyle(fontSize: 15.5, color: Kitchen.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 15.5, color: Kitchen.ink),
                  decoration: InputDecoration(
                    hintText: s[K.kitchenSearch],
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                _CategoryChips(
                  selected: _category,
                  onSelect: (c) => setState(() => _category = c),
                ),
                const SizedBox(height: 22),
                if (browsing) ...[
                  _SectionTitle(s[K.recipeOfDay]),
                  const SizedBox(height: 12),
                  _FeaturedCard(recipe: featured),
                  const SizedBox(height: 26),
                  _SectionTitle(s[K.popularWeek]),
                  const SizedBox(height: 12),
                ],
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 40,
                          color: Kitchen.line,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s[K.noRecipes],
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: Kitchen.muted,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  _RecipeGrid(recipes: list),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: EchoFonts.display,
        fontFamilyFallback: EchoFonts.fallback,
        fontSize: 21,
        fontWeight: FontWeight.w600,
        color: Kitchen.ink,
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelect});

  final RecipeCategory? selected;
  final ValueChanged<RecipeCategory?> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final options = <(RecipeCategory?, String)>[
      (null, s[K.catAll]),
      (RecipeCategory.stews, s[K.catStews]),
      (RecipeCategory.fasting, s[K.catFasting]),
      (RecipeCategory.breakfast, s[K.catBreakfast]),
      (RecipeCategory.drinks, s[K.catDrinks]),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final (category, label) in options) ...[
            _Chip(
              label: label,
              selected: category == selected,
              onTap: () => onSelect(category),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Kitchen.terracotta : Colors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? Kitchen.terracotta : Kitchen.line,
            width: 1.5,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : Kitchen.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Big card for the recipe of the day.
class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: Kitchen.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openRecipe(context, recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: recipe.art.background,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Center(
                  child: SizedBox(
                    height: 190,
                    child: DishArtView(art: recipe.art, seed: recipe.id),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.name.of(lang), style: kitchenSerif(22)),
                  const SizedBox(height: 4),
                  Text(
                    recipe.blurb.of(lang),
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.4,
                      color: Kitchen.muted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  RecipeMeta(recipe: recipe, showServings: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two recipe cards to a row.
class _RecipeGrid extends StatelessWidget {
  const _RecipeGrid({required this.recipes});

  final List<Recipe> recipes;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < recipes.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _RecipeCard(recipe: recipes[i])),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < recipes.length
                      ? _RecipeCard(recipe: recipes[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Kitchen.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openRecipe(context, recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: recipe.art.background,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: DishArtView(art: recipe.art, seed: recipe.id),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name.of(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kitchenSerif(16.5),
                  ),
                  const SizedBox(height: 6),
                  RecipeMeta(recipe: recipe, compact: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openRecipe(BuildContext context, Recipe recipe) {
  FocusScope.of(context).unfocus();
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => RecipeScreen(recipe: recipe)));
}
