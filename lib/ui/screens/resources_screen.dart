import 'package:flutter/material.dart';

import '../../content/models.dart';
import '../../content/resources.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/adult_page_header.dart';

/// Adult tab "Resources": short guides, each opening as a screen in the app
/// (nothing is downloaded, so nothing lands in the phone's Downloads).
class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            AdultPageHeader(
              title: s[K.tabResources],
              subtitle: s[K.resourcesSubtitle],
            ),
            const SizedBox(height: 22),
            for (final guide in resourceGuides) ...[
              _GuideCard(guide: guide),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

/// Icon and tile colour for each guide. Plain, neutral icons: nothing that
/// gives the app away to someone glancing at the screen.
(IconData, Color) _look(GuideKind kind) => switch (kind) {
  GuideKind.signs => (Icons.flag_outlined, const Color(0xFFFBE4D8)),
  GuideKind.chatPrivacy => (
    Icons.lock_outline_rounded,
    const Color(0xFFF0E3EE),
  ),
  GuideKind.helpFriend => (
    Icons.volunteer_activism_outlined,
    const Color(0xFFE3EFE6),
  ),
  GuideKind.helplines => (Icons.call_outlined, const Color(0xFFF3EADB)),
};

class GuideIcon extends StatelessWidget {
  const GuideIcon(this.kind, {super.key, this.size = 48});

  final GuideKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, tile) = _look(kind);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tile,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.48, color: EchoColors.ink),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});

  final ResourceGuide guide;

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: EchoColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openGuide(context, guide.kind),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              GuideIcon(guide.kind),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(guide.title.of(lang), style: storySerif(19)),
                    const SizedBox(height: 3),
                    Text(
                      guide.blurb.of(lang),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: EchoColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: EchoColors.inkSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a guide full screen (above the tab bar).
void openGuide(BuildContext context, GuideKind kind) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ResourceGuideScreen(kind: kind)),
  );
}

/// One guide: intro, then numbered points, then any small print.
class ResourceGuideScreen extends StatelessWidget {
  const ResourceGuideScreen({super.key, required this.kind});

  final GuideKind kind;

  @override
  Widget build(BuildContext context) {
    final lang = context.session.lang;
    final guide = guideOf(kind);
    final note = guide.note?.of(lang);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            AdultPageHeader(
              title: guide.title.of(lang),
              titleSize: 32,
              badge: GuideIcon(kind, size: 52),
            ),
            const SizedBox(height: 10),
            Text(
              guide.intro.of(lang),
              style: const TextStyle(
                fontSize: 16.5,
                height: 1.5,
                color: EchoColors.inkSoft,
              ),
            ),
            const SizedBox(height: 24),
            for (final (i, point) in guide.points.indexed) ...[
              // Helplines: the emergency number stands out.
              if (kind == GuideKind.helplines && i == 0)
                _UrgentPoint(point: point, lang: lang)
              else
                _Point(number: i + 1, point: point, lang: lang),
              const SizedBox(height: 18),
            ],
            if (note != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 17,
                      color: EchoColors.inkSoft,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: EchoColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.number, required this.point, required this.lang});

  final int number;
  final GuidePoint point;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: EchoColors.tint,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: EchoColors.brand,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                point.title.of(lang),
                style: const TextStyle(
                  fontSize: 16.5,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                  color: EchoColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                point.body.of(lang),
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: EchoColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UrgentPoint extends StatelessWidget {
  const _UrgentPoint({required this.point, required this.lang});

  final GuidePoint point;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: StoryColors.warnFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: StoryColors.warnBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_police_outlined,
              color: StoryColors.warnText,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  point.title.of(lang),
                  style: storySerif(24, color: StoryColors.warnText),
                ),
                const SizedBox(height: 2),
                Text(
                  point.body.of(lang),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: StoryColors.warnText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
