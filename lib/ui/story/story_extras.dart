import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../theme.dart';
import 'story_parts.dart';

/// Adult: the end of a story, a check mark and "Story complete". (Kids
/// end on brave stars, in the Kids player.)
class ChapterCompleteView extends StatelessWidget {
  const ChapterCompleteView({
    super.key,
    required this.chapter,
    required this.lang,
  });

  final Chapter chapter;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 104,
            height: 104,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: EchoColors.tint,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: EchoColors.brand,
              size: 60,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            s[K.chapterDone],
            textAlign: TextAlign.center,
            style: storySerif(28),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          chapter.title.of(lang),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: EchoColors.inkSoft,
          ),
        ),
      ],
    );
  }
}
