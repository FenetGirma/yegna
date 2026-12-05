import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/comic_panel.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/quick_exit_button.dart';
import '../widgets/story_gate_sheet.dart';

/// Adult: the first screen of a story, opened from the shelf.
///
///   ‹                                       [Exit]
///   ┌ STORY 1 · 3 PARTS · 9 MIN ───────────────┐
///   │            (cover picture)               │
///   │ ┌Hiwot's new love┐                       │
///   └──────────────────────────────────────────┘
///   You are Hiwot's best friend.
///   She's met someone new…
///   (Spot) › (Choose) › (She reacts)
///   ⓘ This story is about control in a relationship…
///   [ Start Part 1 → ]
///
/// "Start Part n" opens the "Before you begin" age pop-up.
class StoryStartScreen extends StatelessWidget {
  const StoryStartScreen({
    super.key,
    required this.story,
    required this.chapter,
    this.number = 1,
  });

  final Story story;

  /// Part to start (the first one not finished yet).
  final int chapter;

  /// Position on the shelf ("Story 1").
  final int number;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final info = story.shelf!;
    final note = info.note?.of(lang);

    return Scaffold(
      backgroundColor: EchoColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    // Same round back button as the shelves.
                    CircleIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: s[K.back],
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    const QuickExitButton(labelled: true),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                children: [
                  ComicPanel(
                    image: info.startImage ?? story.coverImage,
                    caption: s.fmt(K.storyMeta, {
                      'n': number,
                      'min': info.minutes,
                    }),
                    title: info.title.of(lang),
                    aspectRatio: 1.16,
                  ),
                  const SizedBox(height: 22),
                  if (info.role != null)
                    Semantics(
                      header: true,
                      child: Text(info.role!.of(lang), style: storySerif(24)),
                    ),
                  if (info.intro != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      info.intro!.of(lang),
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: EchoColors.inkSoft,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  const _HowItWorks(),
                  if (note != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 13, 16, 14),
                      decoration: BoxDecoration(
                        color: EchoColors.tint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.info_outline_rounded,
                              size: 19,
                              color: EchoColors.ink,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              note,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.45,
                                fontWeight: FontWeight.w700,
                                color: EchoColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        primary: FilledButton(
          onPressed: () =>
              showStoryGate(context, story: story, chapter: chapter),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  s[K.startStory],
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Spot › Choose › She reacts: what you do in the story, in three steps.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget step(IconData icon, K title, K hint) => Expanded(
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: EchoColors.tint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 21, color: EchoColors.ink),
          ),
          const SizedBox(height: 8),
          Text(
            s[title],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: EchoColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            s[hint],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: EchoColors.inkSoft,
            ),
          ),
        ],
      ),
    );
    const arrow = Padding(
      padding: EdgeInsets.only(top: 13),
      child: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: EchoColors.line,
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        step(Icons.flag_outlined, K.stepSpot, K.stepSpotHint),
        arrow,
        step(Icons.pan_tool_alt_outlined, K.stepChoose, K.stepChooseHint),
        arrow,
        step(Icons.favorite_border_rounded, K.stepReacts, K.stepReactsHint),
      ],
    );
  }
}
