import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';

/// MVP 19 (first version): "Need to talk to someone?"
///
/// Only the national police emergency number is listed. Helplines and
/// services must be added once confirmed with partner organisations.
Future<void> showHelpSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final s = sheetContext.s;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: EchoColors.tint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: EchoColors.brand,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                s[K.notAlone],
                textAlign: TextAlign.center,
                style: storySerif(26),
              ),
              const SizedBox(height: 6),
              Text(
                s[K.notYourFault],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: EchoColors.inkSoft,
                ),
              ),
              const SizedBox(height: 20),
              _HelpRow(
                icon: Icons.local_police_rounded,
                text: s[K.inDanger],
                urgent: true,
                call: '991',
              ),
              const SizedBox(height: 10),
              _HelpRow(
                icon: Icons.people_alt_rounded,
                text: s[K.trustedPerson],
              ),
              const SizedBox(height: 10),
              _HelpRow(
                icon: Icons.local_hospital_rounded,
                text: s[K.helpCentres],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(s[K.close]),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _HelpRow extends StatelessWidget {
  const _HelpRow({
    required this.icon,
    required this.text,
    this.urgent = false,
    this.call,
  });

  final IconData icon;
  final String text;

  /// Emergency row: warm warning colours.
  final bool urgent;

  /// A number to call: a big "Call …" button under the text. It opens the
  /// phone's dialer; nothing is dialled without the reader.
  final String? call;

  @override
  Widget build(BuildContext context) {
    final accent = urgent ? StoryColors.warnText : EchoColors.brand;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: urgent ? StoryColors.warnFill : EchoColors.mist,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: urgent ? StoryColors.warnBorder : EchoColors.line,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15.5,
                    height: 1.4,
                    fontWeight: urgent ? FontWeight.w800 : FontWeight.w600,
                    color: urgent ? StoryColors.warnText : EchoColors.ink,
                  ),
                ),
              ),
            ],
          ),
          if (call != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: call)),
              style: FilledButton.styleFrom(
                backgroundColor: StoryColors.warnText,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: const StadiumBorder(),
                textStyle: buttonText(16, FontWeight.w800),
              ),
              icon: const Icon(Icons.phone_rounded, size: 20),
              label: Text('${context.s[K.call]} $call'),
            ),
          ],
        ],
      ),
    );
  }
}
