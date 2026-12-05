import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/lang.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';

// Text that changes language fades out fully, then the new text fades in
// (no moment where the two scripts overlap).
const _swap = Duration(milliseconds: 320);
const _swapIn = Interval(0.45, 1, curve: Curves.easeOut);
const _swapOut = Interval(0.45, 1, curve: Curves.easeIn);

/// The language switch, in two sizes. Both open [showLanguageSheet].
///
///   LanguagePill    ( 🌐  English  ⌄ )   where there is room (mode picker)
///   LanguageButton  ( EN )               in tight top bars
///
/// Each language is always shown in its own script, so people can find
/// theirs whatever language the app is in now.
class LanguagePill extends StatelessWidget {
  const LanguagePill({super.key, this.compact = false});

  /// The short name (e.g. "አማ", "EN") for tight bars, such as the Kids
  /// story's top bar.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    return Semantics(
      button: true,
      label: '${context.s[K.language]}: ${lang.nativeName}',
      excludeSemantics: true,
      child: Tooltip(
        message: context.s[K.language],
        child: Material(
          color: Colors.white,
          shape: const StadiumBorder(
            side: BorderSide(color: EchoColors.line, width: 1.5),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => showLanguageSheet(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: EchoColors.tint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.language_rounded,
                      size: 18,
                      color: EchoColors.brand,
                    ),
                  ),
                  const SizedBox(width: 9),
                  AnimatedSwitcher(
                    duration: _swap,
                    switchInCurve: _swapIn,
                    switchOutCurve: _swapOut,
                    child: Text(
                      compact ? lang.short : lang.nativeName,
                      key: ValueKey(lang),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: EchoColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: EchoColors.inkSoft,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round 44px button showing the current language's short name (አማ, AO,
/// ትግ, EN), matching the other round top-bar buttons.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    return Semantics(
      button: true,
      label: '${context.s[K.language]}: ${lang.nativeName}',
      excludeSemantics: true,
      child: Tooltip(
        message: context.s[K.language],
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(
            side: BorderSide(color: EchoColors.line, width: 1.5),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showLanguageSheet(context),
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: Text(
                  lang.short,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: EchoColors.brand,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Choose your language": one row per language. Picking one switches the
/// whole app at once (the sheet's own title too), then the sheet closes.
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends StatefulWidget {
  const _LanguageSheet();

  @override
  State<_LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends State<_LanguageSheet> {
  bool _closing = false;

  Future<void> _pick(Lang lang) async {
    if (_closing) return;
    final session = SessionScope.read(context);
    HapticFeedback.selectionClick();
    if (lang == session.lang) {
      Navigator.pop(context);
      return;
    }
    _closing = true;
    session.setLang(lang);
    // A beat to see the check land and the sheet switch language.
    await Future<void>.delayed(const Duration(milliseconds: 460));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final current = context.session.lang;
    final s = context.s;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: EchoColors.tint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.language_rounded,
                      size: 22,
                      color: EchoColors.brand,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: _swap,
                      switchInCurve: _swapIn,
                      switchOutCurve: _swapOut,
                      layoutBuilder: (child, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, ?child],
                      ),
                      child: Semantics(
                        key: ValueKey(current),
                        header: true,
                        child: Text(s[K.chooseLanguage], style: storySerif(24)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final lang in switcherLanguages) ...[
              _LanguageRow(
                lang: lang,
                selected: lang == current,
                onTap: () => _pick(lang),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  final Lang lang;
  final bool selected;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    // English needs no English name under it.
    final showEnglish = lang.englishName != lang.nativeName;

    return Semantics(
      button: true,
      selected: selected,
      label: showEnglish
          ? '${lang.nativeName}, ${lang.englishName}'
          : lang.nativeName,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: _duration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? EchoColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? EchoColors.brand : EchoColors.line,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: _duration,
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? EchoColors.brand : EchoColors.tint,
                        shape: BoxShape.circle,
                      ),
                      // Letters fade with the disc, so they never vanish
                      // into it mid-change.
                      child: AnimatedDefaultTextStyle(
                        duration: _duration,
                        style: TextStyle(
                          fontFamily: EchoFonts.body,
                          fontFamilyFallback: EchoFonts.fallback,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                          color: selected ? Colors.white : EchoColors.brand,
                        ),
                        child: Text(lang.short),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            lang.nativeName,
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: EchoColors.ink,
                            ),
                          ),
                          if (showEnglish) ...[
                            const SizedBox(height: 2),
                            Text(
                              lang.englishName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: EchoColors.inkSoft,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _Radio(selected: selected),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round check: an empty ring, or a plum disc with a check that pops in.
class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? EchoColors.brand : Colors.white,
        border: Border.all(
          color: selected ? EchoColors.brand : EchoColors.line,
          width: 2,
        ),
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutBack,
        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
      ),
    );
  }
}
