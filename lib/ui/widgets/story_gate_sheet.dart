import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../flow.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import 'quick_exit_button.dart';

/// MVP 3 + 5 (Adult): "Before you begin", a pop-up over the story start
/// screen when "Start the story" is pressed. In one place it:
///   • asks the reader to confirm they are 13 or older,
///   • gives the story's content note,
///   • reassures: nothing is saved, Exit is always top right.
/// "I'm 13 or older" starts the story; "Not now" (or dragging it down)
/// closes it.
Future<void> showStoryGate(
  BuildContext context, {
  required Story story,
  required int chapter,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _StoryGate(
      story: story,
      chapter: chapter,
      onBegin: () {
        Navigator.pop(sheetContext);
        StoryFlow.startPart(context, story, chapter);
      },
    ),
  );
}

class _StoryGate extends StatelessWidget {
  const _StoryGate({
    required this.story,
    required this.chapter,
    required this.onBegin,
  });

  final Story story;
  final int chapter;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final note = story.chapters[chapter].contentNote?.of(lang);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The sheet covers the screen's Exit, so it carries its own:
            // quick exit stays one tap away.
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(s[K.adultCheckTitle], style: storySerif(28)),
                  ),
                ),
                const SizedBox(width: 12),
                const QuickExitButton(),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              s[K.adultCheckBody],
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
                color: EchoColors.inkSoft,
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                decoration: BoxDecoration(
                  color: StoryColors.warnFill,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: StoryColors.warnText,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        note,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: StoryColors.warnText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            _Reassurance(Icons.lock_outline_rounded, s[K.gateNothingSaved]),
            _Reassurance(Icons.logout_rounded, s[K.gateExitAnytime]),
            const SizedBox(height: 20),
            FilledButton(onPressed: onBegin, child: Text(s[K.ageConfirm])),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: EchoColors.inkSoft,
              ),
              child: Text(s[K.notNow]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reassurance extends StatelessWidget {
  const _Reassurance(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: EchoColors.brand),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: EchoColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
