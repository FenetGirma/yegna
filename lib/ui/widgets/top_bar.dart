import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/session.dart';
import '../../state/session_scope.dart';
import 'common.dart';
import 'language_switcher.dart';
import 'quick_exit_button.dart';

/// Top bar in the mockup style: round back button on the left, an optional
/// centre widget (usually a [StepPill]) and the language switch on the
/// right, followed in Adult mode by Quick exit (MVP 17).
class EchoTopBar extends StatelessWidget implements PreferredSizeWidget {
  const EchoTopBar({super.key, this.center});

  final Widget? center;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: preferredSize.height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              if (canPop)
                CircleIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: context.s[K.back],
                  onPressed: () => Navigator.maybePop(context),
                )
              else
                const SizedBox(width: 44),
              Expanded(child: Center(child: center)),
              const LanguageButton(),
              if (context.session.mode == AppMode.adult) ...[
                const SizedBox(width: 8),
                const QuickExitButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
