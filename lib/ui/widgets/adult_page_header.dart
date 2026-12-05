import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import 'common.dart';
import 'quick_exit_button.dart';

/// Top of every Adult page (the tabs, the stories shelf, the guides): round
/// Back on the left (only when there is somewhere to go back to: not on
/// the home tabs, where the tab bar moves around), Exit on the right, then
/// a big serif title and a short line.
///
///   ‹                                  [Exit]
///   Stories
///   You play the friend who notices.
class AdultPageHeader extends StatelessWidget {
  const AdultPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.titleSize = 40,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final double titleSize;

  /// Optional icon tile above the title (the guides).
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (ModalRoute.of(context)?.canPop ?? false)
              CircleIconButton(
                icon: Icons.chevron_left_rounded,
                tooltip: context.s[K.back],
                onPressed: () => Navigator.maybePop(context),
              ),
            const Spacer(),
            const QuickExitButton(labelled: true),
          ],
        ),
        const SizedBox(height: 18),
        if (badge != null) ...[
          Align(alignment: AlignmentDirectional.centerStart, child: badge),
          const SizedBox(height: 14),
        ],
        Semantics(
          header: true,
          child: Text(title, style: storySerif(titleSize)),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 16.5,
              height: 1.4,
              color: EchoColors.inkSoft,
            ),
          ),
        ],
      ],
    );
  }
}
