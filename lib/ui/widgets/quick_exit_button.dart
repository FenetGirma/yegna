import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../flow.dart';
import '../theme.dart';

/// MVP 17: Quick exit, styled like a familiar "log out" button. Always top
/// right in Adult mode. Wipes everything and instantly shows the Tarik
/// Kitchen recipe page.
///
/// [labelled]: a light outlined pill, log-out icon + "Exit", matching the
/// round outlined back button (the Stories screen). Otherwise a round
/// button with the same icon on a soft tint, so it stands apart from the
/// plain Pause and Sound buttons (story screens). Screen readers and
/// long-press say "Exit".
class QuickExitButton extends StatelessWidget {
  const QuickExitButton({super.key, this.labelled = false});

  final bool labelled;

  static const _icon = Icons.logout_rounded;

  @override
  Widget build(BuildContext context) {
    final label = context.s[K.quickExit];
    void exit() => StoryFlow.quickExit(context);
    const border = BorderSide(color: EchoColors.line, width: 1.5);

    if (!labelled) {
      return IconButton(
        onPressed: exit,
        tooltip: label,
        icon: const Icon(_icon, size: 20),
        style: IconButton.styleFrom(
          backgroundColor: EchoColors.tint,
          foregroundColor: EchoColors.brand,
          side: border,
          fixedSize: const Size.square(44),
        ),
      );
    }

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: const StadiumBorder(side: border),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: exit,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(_icon, color: EchoColors.brand, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: EchoColors.brand,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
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
