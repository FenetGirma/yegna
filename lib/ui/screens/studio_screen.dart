import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../ask/voice_recorder.dart';
import '../../l10n/lang.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../../studio/studio_api.dart';
import '../../studio/studio_data.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/adult_page_header.dart';
import '../widgets/common.dart';

/// Home tab "Studio": organisations that pay for educational stories.
///
///   Studio
///   Write, draw or voice an educational story…
///   ⓘ Sample listings…
///   How it works   ①───②───③
///   My applications (if any)
///   Open calls   [All] [Text] [Illustration] [Voice]
///   ┌ [EB] Enat Bank                     ┐
///   │      Women's money independence…   │
///   │      3,000–8,000 ETB  ▣ ✎   Closes… │
///   └────────────────────────────────────┘
///
/// A call opens its page (pay, what they want, formats) with Apply fixed at
/// the bottom; applying is three short steps. In demo mode ([kStudioDemo])
/// applications stay in this session only.
class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  /// Format filter; null shows every call.
  StoryFormat? _format;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final lang = session.lang;
    final now = DateTime.now();
    // One list: open calls first, soonest deadline first; closed at the end.
    final calls =
        [
          for (final c in studioCalls)
            if (_format == null || c.formats.contains(_format)) c,
        ]..sort((a, b) {
          final open = (a.isOpen(now) ? 0 : 1) - (b.isOpen(now) ? 0 : 1);
          return open != 0 ? open : a.closes.compareTo(b.closes);
        });

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            AdultPageHeader(
              title: context.s[K.tabStudio],
              subtitle: StudioText.subtitle.of(lang),
            ),
            if (kStudioDemo) ...[
              const SizedBox(height: 12),
              _QuietNote(
                icon: Icons.science_outlined,
                text: StudioText.demoNote.of(lang),
              ),
            ],
            const SizedBox(height: 22),
            _SectionLabel(StudioText.howItWorks.of(lang)),
            const SizedBox(height: 12),
            _HowItWorks(lang: lang),
            if (session.applications.isNotEmpty) ...[
              const SizedBox(height: 26),
              _SectionLabel(
                '${StudioText.myApplications.of(lang)} · '
                '${session.applications.length}',
              ),
              const SizedBox(height: 10),
              for (final a in session.applications) ...[
                _ApplicationRow(application: a, lang: lang),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 26),
            Text(StudioText.openCalls.of(lang), style: storySerif(24)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  _Chip(
                    label: StudioText.all.of(lang),
                    selected: _format == null,
                    onTap: () => setState(() => _format = null),
                  ),
                  for (final f in StoryFormat.values)
                    _Chip(
                      label: f.label.of(lang),
                      icon: f.icon,
                      selected: _format == f,
                      onTap: () => setState(() => _format = f),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (calls.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Text(
                  StudioText.noneMatch.of(lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: EchoColors.inkSoft,
                  ),
                ),
              ),
            for (final call in calls) ...[
              _CallCard(call: call, now: now),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── List pieces ─────────────────────────

/// Small spaced capitals, e.g. "HOW IT WORKS".
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12.5,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w900,
          color: EchoColors.inkSoft,
        ),
      ),
    );
  }
}

/// A quiet one-line note with an icon (e.g. "Sample listings…").
class _QuietNote extends StatelessWidget {
  const _QuietNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: EchoColors.mist,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EchoColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 17, color: EchoColors.inkSoft),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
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
    );
  }
}

/// ①───②───③ with a short line under each step.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.lang});

  final Lang lang;

  @override
  Widget build(BuildContext context) {
    final steps = [StudioText.step1, StudioText.step2, StudioText.step3];
    return Stack(
      children: [
        // The line joining the three numbers.
        const Positioned(
          left: 0,
          right: 0,
          top: 15,
          child: FractionallySizedBox(
            widthFactor: 0.68,
            child: Divider(height: 2, thickness: 2, color: EchoColors.line),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, text) in steps.indexed)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 2 ? EchoColors.care : EchoColors.brand,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        text.of(lang),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                          color: EchoColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// One of my applications: format, title · organisation, "Under review".
class _ApplicationRow extends StatelessWidget {
  const _ApplicationRow({required this.application, required this.lang});

  final StudioApplication application;
  final Lang lang;

  @override
  Widget build(BuildContext context) {
    final call = studioCallById(application.callId);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: EchoColors.tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          OrgAvatar(call, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  application.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: EchoColors.ink,
                  ),
                ),
                Text(
                  call.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: EchoColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _Pill(
            StudioText.underReview.of(lang),
            icon: Icons.hourglass_top_rounded,
          ),
        ],
      ),
    );
  }
}

/// A filter chip: white with a line, plum when chosen.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : EchoColors.brand;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? EchoColors.brand : Colors.white,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? EchoColors.brand : EchoColors.line,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(icon == null ? 16 : 12, 9, 16, 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: fg,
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

/// A small rounded label (e.g. "Under review", "Closed").
class _Pill extends StatelessWidget {
  const _Pill(this.label, {this.icon, this.muted = false});

  final String label;
  final IconData? icon;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final fg = muted ? EchoColors.inkSoft : EchoColors.brand;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: ShapeDecoration(
        color: muted ? const Color(0xFFEFEAED) : Colors.white,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded square with the organisation's initials on its colour.
class OrgAvatar extends StatelessWidget {
  const OrgAvatar(this.call, {super.key, this.size = 48});

  final StudioCall call;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: call.color,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        call.initials,
        style: storySerif(size * 0.38, color: EchoColors.brandDark),
      ),
    );
  }
}

String _number(int n) =>
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

String payRange(StudioCall c, Lang lang) =>
    '${_number(c.payMin)}–${_number(c.payMax)} ${StudioText.birr.of(lang)}';

const _monthsEn = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _monthsAm = [
  'ጃንዩ', 'ፌብሩ', 'ማርች', 'ኤፕሪ', 'ሜይ', 'ጁን', //
  'ጁላይ', 'ኦገስ', 'ሴፕቴ', 'ኦክቶ', 'ኖቬም', 'ዲሴም',
];

String _date(DateTime d, Lang lang) {
  final months = lang == Lang.en || lang == Lang.om ? _monthsEn : _monthsAm;
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

String closesLabel(StudioCall c, Lang lang, DateTime now) => c.isOpen(now)
    ? '${StudioText.closes.of(lang)} ${_date(c.closes, lang)}'
    : StudioText.closed.of(lang);

/// One call: who, what they want, the pay, formats and the deadline.
class _CallCard extends StatelessWidget {
  const _CallCard({required this.call, required this.now});

  final StudioCall call;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final lang = session.lang;
    final open = call.isOpen(now);
    final applied = session.hasApplied(call.id);

    return Opacity(
      opacity: open ? 1 : 0.55,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: EchoColors.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => StudioCallScreen(callId: call.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OrgAvatar(call),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            call.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: storySerif(18),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            call.topic.of(lang),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: EchoColors.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, thickness: 1, color: EchoColors.line),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // The pay always shows in full; the date gives way.
                    Text(
                      payRange(call, lang),
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: EchoColors.care,
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (final f in call.formats)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 4),
                        child: Tooltip(
                          message: f.label.of(lang),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
                              color: EchoColors.tint,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              f.icon,
                              size: 15,
                              color: EchoColors.brand,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: applied
                            ? _Pill(
                                StudioText.underReview.of(lang),
                                icon: Icons.hourglass_top_rounded,
                              )
                            : open
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.event_rounded,
                                    size: 14,
                                    color: EchoColors.inkSoft,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _date(call.closes, lang),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: EchoColors.inkSoft,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : _Pill(StudioText.closed.of(lang), muted: true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── A call's page ─────────────────────────

/// One organisation's call: the pay, what they want, the formats, how
/// payment works, and Apply fixed at the bottom.
class StudioCallScreen extends StatelessWidget {
  const StudioCallScreen({super.key, required this.callId});

  final String callId;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final lang = session.lang;
    final call = studioCallById(callId);
    final now = DateTime.now();
    final open = call.isOpen(now);
    final applied = session.hasApplied(call.id);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            AdultPageHeader(
              title: call.name,
              titleSize: 30,
              subtitle: call.kind.label.of(lang),
              badge: OrgAvatar(call, size: 56),
            ),
            const SizedBox(height: 18),
            // The pay, the deadline and who it's for, at a glance.
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          payRange(call, lang),
                          style: storySerif(24, color: EchoColors.care),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          StudioText.perStory.of(lang),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: EchoColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _Pill(
                        closesLabel(call, lang, now),
                        icon: Icons.event_rounded,
                        muted: !open,
                      ),
                      _Pill(call.audience.of(lang), icon: Icons.people_rounded),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(StudioText.about.of(lang)),
            const SizedBox(height: 8),
            _Body(call.about.of(lang)),
            const SizedBox(height: 24),
            _SectionLabel(StudioText.lookingFor.of(lang)),
            const SizedBox(height: 10),
            for (final item in call.lookingFor)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: EchoColors.brand,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _Body(item.of(lang))),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            _SectionLabel(StudioText.formats.of(lang)),
            const SizedBox(height: 10),
            for (final f in call.formats)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: EchoColors.tint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(f.icon, size: 19, color: EchoColors.brand),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.label.of(lang),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: EchoColors.ink,
                            ),
                          ),
                          Text(
                            f.hint.of(lang),
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.35,
                              color: EchoColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                color: EchoColors.mist,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: EchoColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        size: 18,
                        color: EchoColors.brand,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        StudioText.howPaid.of(lang),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: EchoColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    StudioText.howPaidBody.of(lang),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: EchoColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        primary: FilledButton.icon(
          onPressed: open && !applied
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StudioApplyScreen(callId: call.id),
                  ),
                )
              : null,
          icon: Icon(
            applied
                ? Icons.hourglass_top_rounded
                : open
                ? Icons.send_rounded
                : Icons.lock_clock_rounded,
          ),
          label: Text(
            applied
                ? StudioText.applied.of(lang)
                : open
                ? StudioText.apply.of(lang)
                : StudioText.closed.of(lang),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15.5,
        height: 1.5,
        color: EchoColors.ink,
      ),
    );
  }
}

// ───────────────────────── Applying (3 steps) ─────────────────────────

/// Applying, in three short steps with Back / Next at the bottom:
///
///   1  Your story     the format (big tiles), then the file or a recording
///   2  About it       title and summary
///   3  Your details   name, phone, how to be paid, "my own work"
///
/// Each step checks itself before moving on.
class StudioApplyScreen extends StatefulWidget {
  const StudioApplyScreen({super.key, required this.callId});

  final String callId;

  @override
  State<StudioApplyScreen> createState() => _StudioApplyScreenState();
}

class _StudioApplyScreenState extends State<StudioApplyScreen> {
  static const _maxBytes = 20 * 1024 * 1024;
  static const _steps = 3;

  final _aboutForm = GlobalKey<FormState>();
  final _detailsForm = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _summary = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _account = TextEditingController();

  late final StudioCall _call = studioCallById(widget.callId);
  late StoryFormat _format = _call.formats.first;
  PayoutMethod _payout = PayoutMethod.telebirr;
  StoryFile? _file;
  bool _ownWork = false;
  bool _sending = false;
  String? _fileError;
  int _step = 0;

  /// Steps already tried with Next (their problems then show).
  final Set<int> _tried = {};

  VoiceRecorder? _recorder;
  bool _recording = false;
  Duration _elapsed = Duration.zero;
  Timer? _timer;

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _name.dispose();
    _phone.dispose();
    _account.dispose();
    _timer?.cancel();
    _recorder?.dispose();
    super.dispose();
  }

  Lang get _lang => SessionScope.read(context).lang;

  // ---------------------------------------------------------------- file

  Future<void> _pickFile() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _format.extensions,
      );
      if (picked == null) return;
      final size = picked.lengthSync() ?? await picked.length() ?? 0;
      if (size > _maxBytes) {
        setState(() => _fileError = StudioText.fileTooBig.of(_lang));
        return;
      }
      final bytes = await picked.readAsBytes();
      setState(() {
        _fileError = null;
        _file = StoryFile(
          bytes: bytes,
          filename: picked.name,
          mimeType: mimeTypeFor(picked.name),
        );
      });
    } catch (e) {
      setState(() => _fileError = '$e');
    }
  }

  Future<void> _toggleRecording() async {
    final recorder = _recorder ??= VoiceRecorder();
    if (_recording) {
      _timer?.cancel();
      final rec = await recorder.stop();
      setState(() {
        _recording = false;
        if (rec != null) {
          _fileError = null;
          _file = StoryFile(
            bytes: rec.bytes,
            filename: rec.filename,
            mimeType: rec.mimeType,
          );
        }
      });
      return;
    }
    try {
      if (!await recorder.hasPermission()) {
        setState(() => _fileError = StudioText.micDenied.of(_lang));
        return;
      }
      await recorder.start();
      HapticFeedback.mediumImpact();
      setState(() {
        _recording = true;
        _elapsed = Duration.zero;
        _fileError = null;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
      });
    } catch (e) {
      setState(() => _fileError = '$e');
    }
  }

  // ---------------------------------------------------------- the steps

  bool _stepOk(int step) => switch (step) {
    0 => _file != null && !_recording,
    1 => _aboutForm.currentState?.validate() ?? false,
    _ => (_detailsForm.currentState?.validate() ?? false) && _ownWork,
  };

  void _next() {
    setState(() => _tried.add(_step));
    if (_step == 0 && _file == null) {
      setState(() => _fileError ??= StudioText.required.of(_lang));
    }
    if (!_stepOk(_step)) return;
    if (_step < _steps - 1) {
      HapticFeedback.selectionClick();
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step == 0 || _sending) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _submit() async {
    final lang = _lang;
    final application = StudioApplication(
      callId: _call.id,
      format: _format,
      title: _title.text.trim(),
      summary: _summary.text.trim(),
      file: _file!,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      payout: _payout,
      account: _payout == PayoutMethod.bank ? _account.text.trim() : '',
    );
    setState(() => _sending = true);
    try {
      await StudioApi.submit(application);
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(StudioText.sendError.of(lang))));
      return;
    }
    if (!mounted) return;
    SessionScope.read(context).addApplication(application);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheet) => _SentSheet(lang: lang),
    );
    if (mounted) Navigator.of(context).pop();
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final titles = [
      StudioText.yourStory,
      StudioText.aboutStory,
      StudioText.yourDetails,
    ];

    return PopScope(
      canPop: _step == 0 && !_recording,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_recording) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              AdultPageHeader(
                title: StudioText.applyTitle.of(lang),
                titleSize: 30,
                subtitle: _call.name,
                badge: OrgAvatar(_call, size: 44),
              ),
              const SizedBox(height: 18),
              _StepProgress(
                step: _step,
                steps: _steps,
                label:
                    '${StudioText.stepOf(_step + 1, _steps, lang)} · '
                    '${titles[_step].of(lang)}',
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    0 => _storyStep(lang),
                    1 => _aboutStep(lang),
                    _ => _detailsStep(lang),
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomActions(
          secondary: OutlinedButton(
            onPressed: _sending || _recording ? null : _back,
            child: Text(s[K.back]),
          ),
          primary: FilledButton(
            onPressed: _sending || _recording ? null : _next,
            child: _sending
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    _step < _steps - 1
                        ? s[K.next]
                        : (kStudioDemo
                                  ? StudioText.submitDemo
                                  : StudioText.submit)
                              .of(lang),
                  ),
          ),
        ),
      ),
    );
  }

  /// Step 1: the format (big tiles), then the file or a recording.
  Widget _storyStep(Lang lang) {
    final file = _file;
    final error = _tried.contains(0) || _fileError != null ? _fileError : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, f) in _call.formats.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _FormatTile(
                  format: f,
                  lang: lang,
                  selected: _format == f,
                  onTap: _recording
                      ? null
                      : () => setState(() {
                          if (_format != f) _file = null;
                          _format = f;
                          _fileError = null;
                        }),
                ),
              ),
            ],
            // Keep tiles a sensible width when only one or two formats.
            for (var i = _call.formats.length; i < 3; i++) ...[
              const SizedBox(width: 10),
              const Expanded(child: SizedBox()),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _format.hint.of(lang),
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.4,
            color: EchoColors.inkSoft,
          ),
        ),
        const SizedBox(height: 16),
        if (file != null)
          _FileChip(
            icon: _format.icon,
            name:
                _format == StoryFormat.voice &&
                    file.filename.startsWith('voice.')
                ? StudioText.recorded.of(lang)
                : file.filename,
            size: file.sizeLabel,
            onRemove: _sending ? null : () => setState(() => _file = null),
          )
        else if (_format == StoryFormat.voice)
          _RecordPanel(
            recording: _recording,
            elapsed: _elapsed,
            lang: lang,
            onRecord: _toggleRecording,
            onChooseFile: _recording ? null : _pickFile,
          )
        else
          _UploadZone(
            icon: Icons.upload_file_rounded,
            label: StudioText.chooseFile.of(lang),
            onTap: _pickFile,
            error: error != null,
          ),
        const SizedBox(height: 8),
        Text(
          '${StudioText.fileTypes.of(lang)}: '
          '${_format.extensions.map((e) => e.toUpperCase()).join(' · ')}'
          ' · ${StudioText.maxSize.of(lang)}',
          style: const TextStyle(fontSize: 12, color: EchoColors.inkSoft),
        ),
        if (error != null) ...[const SizedBox(height: 8), _ErrorLine(error)],
      ],
    );
  }

  /// Step 2: title and summary.
  Widget _aboutStep(Lang lang) {
    return Form(
      key: _aboutForm,
      autovalidateMode: _tried.contains(1)
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _title,
            textInputAction: TextInputAction.next,
            decoration: _input(StudioText.storyTitle.of(lang)),
            validator: _requiredText,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _summary,
            minLines: 4,
            maxLines: 7,
            maxLength: 600,
            decoration: _input(
              StudioText.summary.of(lang),
              hint: StudioText.summaryHint.of(lang),
            ),
            validator: (v) => (v == null || v.trim().length < 40)
                ? StudioText.summaryHint.of(lang)
                : null,
          ),
        ],
      ),
    );
  }

  /// Step 3: name, phone, how to be paid, and "my own work".
  Widget _detailsStep(Lang lang) {
    final showOwnWork = _tried.contains(2) && !_ownWork;
    return Form(
      key: _detailsForm,
      autovalidateMode: _tried.contains(2)
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            decoration: _input(StudioText.yourName.of(lang)),
            validator: _requiredText,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            decoration: _input(StudioText.phone.of(lang), hint: '09XX XXX XXX'),
            validator: (v) {
              final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
              return digits.length < 9 ? StudioText.required.of(lang) : null;
            },
          ),
          const SizedBox(height: 18),
          Text(
            StudioText.payout.of(lang),
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: EchoColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          _Segmented(
            options: [for (final p in PayoutMethod.values) p.label.of(lang)],
            selected: PayoutMethod.values.indexOf(_payout),
            onSelect: (i) => setState(() => _payout = PayoutMethod.values[i]),
          ),
          if (_payout == PayoutMethod.bank) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _account,
              decoration: _input(StudioText.accountNumber.of(lang)),
              validator: _requiredText,
            ),
          ],
          const SizedBox(height: 18),
          Material(
            color: _ownWork ? EchoColors.tint : EchoColors.mist,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: showOwnWork
                    ? Theme.of(context).colorScheme.error
                    : _ownWork
                    ? EchoColors.brand
                    : EchoColors.line,
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: CheckboxListTile(
              value: _ownWork,
              onChanged: (v) => setState(() => _ownWork = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
              title: Text(
                StudioText.ownWork.of(lang),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  fontWeight: FontWeight.w700,
                  color: EchoColors.ink,
                ),
              ),
            ),
          ),
          if (showOwnWork) ...[
            const SizedBox(height: 6),
            _ErrorLine(StudioText.required.of(lang)),
          ],
        ],
      ),
    );
  }

  String? _requiredText(String? v) =>
      (v == null || v.trim().isEmpty) ? StudioText.required.of(_lang) : null;

  InputDecoration _input(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    hintMaxLines: 2,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: EchoColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: EchoColors.line, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: EchoColors.brand, width: 1.5),
    ),
  );
}

/// "Step 2 of 3 · About your story" over three short bars.
class _StepProgress extends StatelessWidget {
  const _StepProgress({
    required this.step,
    required this.steps,
    required this.label,
  });

  final int step;
  final int steps;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < steps; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= step ? EchoColors.brand : EchoColors.tint,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: EchoColors.ink,
          ),
        ),
      ],
    );
  }
}

/// A big tile to pick the story's format.
class _FormatTile extends StatelessWidget {
  const _FormatTile({
    required this.format,
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  final StoryFormat format;
  final Lang lang;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? EchoColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? EchoColors.brand : EchoColors.line,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
              child: Column(
                children: [
                  Icon(
                    format.icon,
                    size: 26,
                    color: selected ? EchoColors.brand : EchoColors.inkSoft,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    format.label.of(lang),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: selected ? EchoColors.brand : EchoColors.ink,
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

/// A dashed-looking drop area: icon and "Choose a file".
class _UploadZone extends StatelessWidget {
  const _UploadZone({
    required this.icon,
    required this.label,
    required this.onTap,
    this.error = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EchoColors.mist,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: error ? Theme.of(context).colorScheme.error : EchoColors.line,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 26, color: EchoColors.brand),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: EchoColors.brand,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Voice: a big round record button (stop while recording, with the
/// time), and "or choose a file".
class _RecordPanel extends StatelessWidget {
  const _RecordPanel({
    required this.recording,
    required this.elapsed,
    required this.lang,
    required this.onRecord,
    required this.onChooseFile,
  });

  final bool recording;
  final Duration elapsed;
  final Lang lang;
  final VoidCallback onRecord;
  final VoidCallback? onChooseFile;

  @override
  Widget build(BuildContext context) {
    final secs = elapsed.inSeconds;
    final time = '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      decoration: BoxDecoration(
        color: recording ? StoryColors.warnFill : EchoColors.mist,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: recording ? StoryColors.warnBorder : EchoColors.line,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Tooltip(
            message: (recording ? StudioText.stopRecording : StudioText.record)
                .of(lang),
            child: Material(
              color: recording ? EchoColors.orange : EchoColors.brand,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRecord,
                child: SizedBox.square(
                  dimension: 72,
                  child: Icon(
                    recording ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            recording
                ? '${StudioText.recording.of(lang)} · $time'
                : StudioText.tapToRecord.of(lang),
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: recording ? StoryColors.warnText : EchoColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onChooseFile,
            child: Text(StudioText.orChooseFile.of(lang)),
          ),
        ],
      ),
    );
  }
}

/// The chosen file (or recording): icon, name, size, ✕.
class _FileChip extends StatelessWidget {
  const _FileChip({
    required this.icon,
    required this.name,
    required this.size,
    required this.onRemove,
  });

  final IconData icon;
  final String name;
  final String size;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5EE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: EchoColors.care),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: EchoColors.ink,
                  ),
                ),
                Text(
                  size,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: EchoColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: EchoColors.care),
          IconButton(
            tooltip: context.s[K.close],
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Two or more options on a soft track; the chosen one is a white pill.
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EchoColors.tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final (i, label) in options.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selected,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: i == selected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: i == selected
                                ? FontWeight.w900
                                : FontWeight.w700,
                            color: i == selected
                                ? EchoColors.brand
                                : EchoColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

/// After sending: a green check, "Application saved" (demo) or "sent",
/// and what happens next.
class _SentSheet extends StatelessWidget {
  const _SentSheet({required this.lang});

  final Lang lang;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5EE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: EchoColors.care,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              (kStudioDemo ? StudioText.savedTitle : StudioText.sentTitle).of(
                lang,
              ),
              textAlign: TextAlign.center,
              style: storySerif(26),
            ),
            const SizedBox(height: 8),
            Text(
              StudioText.sentBody.of(lang),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15.5,
                height: 1.45,
                color: EchoColors.ink,
              ),
            ),
            if (kStudioDemo) ...[
              const SizedBox(height: 10),
              Text(
                StudioText.savedBody.of(lang),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: EchoColors.inkSoft,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.s[K.done]),
            ),
          ],
        ),
      ),
    );
  }
}
