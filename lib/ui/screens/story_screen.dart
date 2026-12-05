import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../state/session_scope.dart';
import '../story/adult_story.dart';
import '../story/kids_story.dart';
import '../theme.dart';

/// Plays one chapter of the current story: the Kids player for Kids
/// stories, the comic-book player for Adult ones. Both share one shape
/// (picture on top, the words below, one step at a time).
class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key, required this.chapterIndex});

  final int chapterIndex;

  @override
  Widget build(BuildContext context) {
    final run = context.session.run;
    if (run == null) {
      return const Scaffold(backgroundColor: EchoColors.background);
    }
    return run.story.kind == StoryKind.littleOnes
        ? KidsStoryScreen(chapterIndex: chapterIndex)
        : AdultStoryScreen(chapterIndex: chapterIndex);
  }
}
