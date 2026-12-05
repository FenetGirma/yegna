import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../content/models.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../theme.dart';
import 'story_parts.dart';

/// Adult: "What do you do?" with the replies as cards, two to a row (an
/// odd last card takes the full row). Each card has a small icon, a short
/// name ("Notice gently") and the words in italics. The picked card gets
/// a plum outline and a check. Once confirmed, the picked card stays, with
/// the character's reaction and the trust change underneath.
class ChoiceCards extends StatelessWidget {
  const ChoiceCards({
    super.key,
    required this.story,
    required this.beat,
    required this.lang,
    required this.selected,
    required this.reacted,
    required this.counted,
    required this.trust,
    required this.onSelect,
  });

  final Story story;
  final ChoiceBeat beat;
  final Lang lang;
  final int? selected;
  final int? reacted;
  final bool counted;
  final int trust;
  final ValueChanged<int> onSelect;

  /// Icon-chip tints, by position. They are not tied to kind or unkind
  /// replies, so the colours give nothing away.
  static const _tints = [
    Color(0xFFFBE4D8), // peach
    Color(0xFFF0E3EE), // lilac
    Color(0xFFF3EADB), // sand
    Color(0xFFE3EFE6), // sage
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final options = beat.options;

    Widget card(int i, {bool locked = false}) => _ChoiceCard(
      option: options[i],
      lang: lang,
      tint: _tints[i % _tints.length],
      selected: locked || selected == i,
      onTap: locked ? null : () => onSelect(i),
    );

    final rows = <Widget>[];
    for (var i = 0; i < options.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        i + 1 < options.length
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: card(i)),
                    const SizedBox(width: 10),
                    Expanded(child: card(i + 1)),
                  ],
                ),
              )
            : card(i),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(beat.prompt.of(lang), style: storySerif(26)),
        ),
        const SizedBox(height: 14),
        if (reacted == null)
          ...rows
        else ...[
          card(reacted!, locked: true),
          const SizedBox(height: 12),
          _Reaction(line: options[reacted!].reaction, story: story, lang: lang),
          const SizedBox(height: 12),
          if (counted)
            _TrustRow(delta: options[reacted!].trust, trust: trust)
          else
            StatusLine(
              text: s[K.firstReplyCounts],
              icon: Icons.explore_outlined,
              color: EchoColors.brand,
            ),
        ],
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.option,
    required this.lang,
    required this.tint,
    required this.selected,
    required this.onTap,
  });

  final ReplyOption option;
  final Lang lang;
  final Color tint;
  final bool selected;

  /// Null once the reply is confirmed (the card is just shown).
  final VoidCallback? onTap;

  static IconData _icon(ReplyApproach? approach) => switch (approach) {
    ReplyApproach.confront => Icons.error_outline_rounded,
    ReplyApproach.gentle => Icons.door_front_door_outlined,
    ReplyApproach.listen => Icons.hearing_rounded,
    ReplyApproach.support => Icons.volunteer_activism_outlined,
    ReplyApproach.letPass => Icons.waving_hand_outlined,
    ReplyApproach.normalise => Icons.sentiment_neutral_rounded,
    ReplyApproach.callFamily => Icons.call_outlined,
    ReplyApproach.apologise => Icons.sentiment_dissatisfied_outlined,
    ReplyApproach.boundary => Icons.shield_outlined,
    null => Icons.chat_bubble_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final label = option.label?.of(lang);
    final words = option.text.of(lang);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: selected
          ? const BorderSide(color: EchoColors.brand, width: 2)
          : const BorderSide(color: EchoColors.line, width: 1.5),
    );

    final body = Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  _icon(option.approach),
                  size: 17,
                  color: EchoColors.ink,
                ),
              ),
              if (label != null) ...[
                const SizedBox(width: 9),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: EchoColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          Text(
            option.spoken ? '“$words”' : words,
            style: const TextStyle(
              fontFamily: EchoFonts.display,
              fontFamilyFallback: EchoFonts.fallback,
              fontStyle: FontStyle.italic,
              fontSize: 14,
              height: 1.36,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4A3F47),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      selected: selected,
      // Passthrough: in a row of two, the card stretches to the taller one.
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.white,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onTap!();
                    },
              child: body,
            ),
          ),
          if (selected)
            Positioned(
              top: -7,
              right: -7,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: EchoColors.brand,
                  shape: BoxShape.circle,
                  border: Border.all(color: EchoColors.background, width: 2.5),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// What the character says back.
class _Reaction extends StatelessWidget {
  const _Reaction({
    required this.line,
    required this.story,
    required this.lang,
  });

  final Line line;
  final Story story;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    final speaker = story.member(line.speaker);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: const BoxDecoration(
          color: StoryColors.speechFill,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (speaker != null) ...[
              SpeakerTag(name: speaker.name.of(lang), color: speaker.color),
              const SizedBox(height: 8),
            ],
            Text(
              speaker != null ? '“${line.text.of(lang)}”' : line.text.of(lang),
              style: TextStyle(
                fontSize: 17,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: speaker != null ? EchoColors.ink : EchoColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Trust grew / dropped" plus five hearts for the current trust.
class _TrustRow extends StatelessWidget {
  const _TrustRow({required this.delta, required this.trust});

  final int delta;
  final int trust;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final up = delta > 0;
    final color = up ? StoryColors.careText : StoryColors.warnText;
    final hearts = (trust / 10).clamp(0, 5).round();
    return Row(
      children: [
        Expanded(
          child: StatusLine(
            text: s[up ? K.trustUp : K.trustDown],
            icon: up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            color: color,
          ),
        ),
        Semantics(
          label: '${s[K.trust]}: $hearts / 5',
          excludeSemantics: true,
          child: Row(
            children: [
              for (var i = 0; i < 5; i++)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: i < hearts ? 1 : 0),
                  duration: Duration(milliseconds: 250 + i * 80),
                  builder: (context, v, _) => Icon(
                    v > 0.5
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: Color.lerp(EchoColors.line, EchoColors.brand, v),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
