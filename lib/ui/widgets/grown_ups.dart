import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../content/little_ones.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import 'help_sheet.dart';
import 'language_switcher.dart';

/// Kids: the quiet "For grown-ups" door. A sum only a grown-up can answer
/// (a child who can't read or multiply yet won't get through by tapping),
/// then the grown-ups' sheet: language, where to get help, the
/// talk-together questions for every story, and the way out of Kids mode.
Future<void> openGrownUps(BuildContext context) async {
  final passed = await showDialog<bool>(
    context: context,
    builder: (_) => const _GrownUpsGate(),
  );
  if (passed == true && context.mounted) await _showGrownUpsSheet(context);
}

/// "Grown-ups only: what is 6 × 7?" A wrong answer gets a new sum.
class _GrownUpsGate extends StatefulWidget {
  const _GrownUpsGate();

  @override
  State<_GrownUpsGate> createState() => _GrownUpsGateState();
}

class _GrownUpsGateState extends State<_GrownUpsGate> {
  final _rng = math.Random();
  final _answer = TextEditingController();
  late int _a;
  late int _b;
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    _newSum();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _newSum() {
    _a = 3 + _rng.nextInt(7);
    _b = 3 + _rng.nextInt(7);
  }

  void _check() {
    if (int.tryParse(_answer.text.trim()) == _a * _b) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _wrong = true;
      _answer.clear();
      _newSum();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: EchoColors.tint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    size: 21,
                    color: EchoColors.brand,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(s[K.grownUps], style: storySerif(23))),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              s.fmt(K.grownUpsQuestion, {'a': _a, 'b': _b}),
              style: const TextStyle(
                fontSize: 17,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: EchoColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _answer,
              autofocus: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              onSubmitted: (_) => _check(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: EchoColors.ink,
              ),
              decoration: InputDecoration(
                hintText: '?',
                filled: true,
                fillColor: EchoColors.mist,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: EchoColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(
                    color: EchoColors.line,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(
                    color: EchoColors.brand,
                    width: 2,
                  ),
                ),
              ),
            ),
            if (_wrong) ...[
              const SizedBox(height: 10),
              Text(
                s[K.grownUpsWrong],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: StoryColors.warnText,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(s[K.notNow]),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _check,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                  child: Text(s[K.continueLabel]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showGrownUpsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheet) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, scroll) => _GrownUpsSheet(
        scroll: scroll,
        onLeave: () {
          // Close the sheet, then back to "Choose a Mode".
          Navigator.of(sheet).pop();
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    ),
  );
}

class _GrownUpsSheet extends StatelessWidget {
  const _GrownUpsSheet({required this.scroll, required this.onLeave});

  final ScrollController scroll;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final chapters = littleOnesStory.chapters;
    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: EchoColors.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: Text(s[K.grownUps], style: storySerif(27)),
        ),
        const SizedBox(height: 16),
        _SheetRow(
          icon: Icons.translate_rounded,
          title: s[K.language],
          value: lang.nativeName,
          onTap: () => showLanguageSheet(context),
        ),
        _SheetRow(
          icon: Icons.support_rounded,
          title: s[K.helpTitle],
          onTap: () => showHelpSheet(context),
        ),
        _SheetRow(
          icon: Icons.logout_rounded,
          title: s[K.leaveKids],
          onTap: onLeave,
        ),
        const SizedBox(height: 24),
        Text(s[K.discussionTitle], style: storySerif(22)),
        const SizedBox(height: 4),
        Text(
          s[K.discussionIntro],
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: EchoColors.inkSoft,
          ),
        ),
        for (final chapter in chapters) ...[
          const SizedBox(height: 18),
          Text(
            chapter.title.of(lang),
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: EchoColors.brand,
            ),
          ),
          for (final question in chapter.discussion) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 7),
                  child: Icon(Icons.circle, size: 6, color: EchoColors.inkSoft),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question.of(lang),
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: EchoColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// One row: icon, title, an optional current value, and a chevron.
class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: EchoColors.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 21, color: EchoColors.brand),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: EchoColors.ink,
                ),
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: EchoColors.inkSoft,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: EchoColors.inkSoft),
          ],
        ),
      ),
    );
  }
}
