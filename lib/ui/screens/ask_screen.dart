import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../ask/chat_api.dart';
import '../../ask/voice_recorder.dart';
import '../../content/law_questions.dart';
import '../../content/resources.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/help_sheet.dart';
import '../widgets/quick_exit_button.dart';
import 'resources_screen.dart';

/// Adult tab "Ask": one conversation, two kinds of answers.
///
/// Before anything is asked:
///
///   ‹  Ask                       [☎ 991] [Exit]
///   What would you like to ask?
///   Ask about love, safety and your rights.
///   ⛉ Not a crisis service. In danger now? Call the police: 991
///   [ Common questions | Is there a law? ]
///   ✓ Answers written by our team…
///   ┌ Is it normal for a partner to check… ↑ ┐
///   …
///   ( Type or record a question…           🎤 )
///
/// Once something is asked, only the conversation shows, right above the
/// composer; under it, "More questions" (the same cards, in a sheet) and
/// "Delete this chat". The ☎ 991 button stays in the bar throughout.
///
/// * Common questions: answers our team wrote, checked by a mentor. Nothing
///   is generated or sent anywhere.
/// * "Is there a law?" questions, and anything typed or spoken: the AI
///   answers from Ethiopian law via the GBV backend, with the laws it relied
///   on. Its answers are labelled "AI · Ethiopian law".
///
/// Nothing is saved on the phone: the conversation lives only on this
/// screen, and leaving it (Quick exit) or "Delete this chat" also clears it
/// on the server.
class AskScreen extends StatefulWidget {
  const AskScreen({super.key, this.api});

  /// Injectable for tests.
  final ChatApi? api;

  @override
  State<AskScreen> createState() => _AskScreenState();
}

/// Which set of ready questions is showing.
enum _Topic { common, law }

/// One question in the conversation.
sealed class _Entry {}

/// A common question (index into [askItems]), answered by the team.
class _TeamEntry extends _Entry {
  _TeamEntry(this.index);
  final int index;
}

/// A question for the legal assistant and, once it arrives, its reply.
class _AiEntry extends _Entry {
  _AiEntry(this.question, this.call, {this.voice = false});

  /// What was asked; for a voice message, the transcript once known.
  String question;

  /// Sends the question (again, for "Try again").
  final Future<ChatReply> Function() call;
  final bool voice;
  ChatReply? reply;
  String? error;
  bool get pending => reply == null && error == null;
}

class _AskScreenState extends State<AskScreen> {
  late final ChatApi _api = widget.api ?? ChatApi();
  // Made on the first tap of the mic: nothing touches the microphone before.
  VoiceRecorder? _recorderOrNull;
  VoiceRecorder get _recorder => _recorderOrNull ??= VoiceRecorder();
  final _input = TextEditingController();
  final _latest = GlobalKey();

  final List<_Entry> _thread = [];
  final Set<int> _lawAsked = {};
  _Topic _topic = _Topic.common;
  bool _busy = false;
  bool _recording = false;
  Duration _elapsed = Duration.zero;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _recorderOrNull?.dispose();
    _input.dispose();
    _api.reset(); // forget the conversation on the server too
    super.dispose();
  }

  Set<int> get _teamAsked =>
      _thread.whereType<_TeamEntry>().map((e) => e.index).toSet();

  void _askTeam(int i) {
    HapticFeedback.selectionClick();
    setState(() => _thread.add(_TeamEntry(i)));
    _scrollToLatest();
  }

  void _askLaw(int i) {
    _lawAsked.add(i);
    _sendText(lawQuestions[i].of(context.session.lang));
  }

  Future<void> _sendText([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _busy) return;
    HapticFeedback.selectionClick();
    _input.clear();
    FocusScope.of(context).unfocus();
    await _askAi(_AiEntry(text, () => _api.sendText(text)));
  }

  Future<void> _toggleRecording() async {
    if (_busy) return;
    if (_recording) return _stopAndSend();
    final s = context.s;
    try {
      if (!await _recorder.hasPermission()) {
        _snack(s[K.askMicDenied]);
        return;
      }
      await _recorder.start();
    } catch (_) {
      _snack(s[K.askMicDenied]);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _recording = true;
      _elapsed = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= const Duration(minutes: 2)) _stopAndSend();
    });
  }

  Future<void> _stopAndSend() async {
    _timer?.cancel();
    setState(() => _recording = false);
    final rec = await _recorder.stop();
    if (!mounted) return;
    if (rec == null) {
      _snack(context.s[K.askVoiceShort]);
      return;
    }
    await _askAi(
      _AiEntry(
        '',
        () => _api.sendVoice(
          rec.bytes,
          filename: rec.filename,
          mimeType: rec.mimeType,
        ),
        voice: true,
      ),
    );
  }

  Future<void> _cancelRecording() async {
    _timer?.cancel();
    await _recorder.cancel();
    setState(() => _recording = false);
  }

  Future<void> _askAi(_AiEntry entry) async {
    setState(() {
      _busy = true;
      _thread.add(entry);
    });
    _scrollToLatest();
    await _run(entry);
  }

  Future<void> _retry(_AiEntry entry) async {
    if (_busy) return;
    HapticFeedback.selectionClick();
    setState(() {
      _busy = true;
      entry.error = null;
    });
    await _run(entry);
  }

  Future<void> _run(_AiEntry entry) async {
    try {
      final reply = await entry.call();
      entry.reply = reply;
      if (entry.voice && (reply.transcript?.isNotEmpty ?? false)) {
        entry.question = reply.transcript!;
      }
    } on ApiException catch (e) {
      entry.error = e.isRateLimited && e.retryAfterSeconds != null
          ? '${e.message} (${e.retryAfterSeconds}s)'
          : e.message;
    } catch (_) {
      entry.error = mounted ? context.s[K.askError] : '';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _scrollToLatest();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _latest.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.08,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _snack(String text) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Clears the conversation here and on the server; the questions come back.
  void _clearChat() {
    if (_busy) return;
    HapticFeedback.mediumImpact();
    _api.reset();
    setState(() {
      _thread.clear();
      _lawAsked.clear();
    });
  }

  /// The ready questions not yet asked. [before] runs first when one is
  /// tapped (e.g. closing the sheet they are shown in).
  Widget _questions({
    required ValueChanged<_Topic> onTopic,
    VoidCallback? before,
  }) {
    final lang = context.session.lang;
    final teamAsked = _teamAsked;
    VoidCallback then(VoidCallback ask) => () {
      before?.call();
      ask();
    };
    return _Questions(
      topic: _topic,
      onTopic: (t) {
        HapticFeedback.selectionClick();
        setState(() => _topic = t);
        onTopic(t);
      },
      common: [
        for (var i = 0; i < askItems.length; i++)
          if (!teamAsked.contains(i))
            (
              text: askItems[i].question.of(lang),
              onTap: then(() => _askTeam(i)),
            ),
      ],
      law: [
        for (var i = 0; i < lawQuestions.length; i++)
          if (!_lawAsked.contains(i))
            (
              text: lawQuestions[i].of(lang),
              onTap: _busy ? null : then(() => _askLaw(i)),
            ),
      ],
    );
  }

  bool get _questionsLeft =>
      _teamAsked.length < askItems.length ||
      _lawAsked.length < lawQuestions.length;

  /// "More questions": the same switch and cards, in a sheet, so the
  /// conversation stays next to the composer.
  Future<void> _openQuestions() async {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    final s = context.s;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.82,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s[K.askMore], style: storySerif(26)),
                const SizedBox(height: 16),
                _questions(
                  onTopic: (_) => setSheet(() {}),
                  before: () => Navigator.pop(sheet),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final started = _thread.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _AskBar(divider: started),
            Expanded(
              // Not lazy: the page is short, and every exchange must exist so
              // a new answer can be scrolled into view.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: started
                      ? [
                          for (final (n, entry) in _thread.indexed)
                            KeyedSubtree(
                              key: n == _thread.length - 1 ? _latest : null,
                              child: switch (entry) {
                                _TeamEntry(:final index) => _TeamExchange(
                                  item: askItems[index],
                                ),
                                _AiEntry() => _AiExchange(
                                  entry: entry,
                                  onRetry: _busy ? null : () => _retry(entry),
                                ),
                              },
                            ),
                          const SizedBox(height: 22),
                          _EaseIn(
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (_questionsLeft)
                                  _PillButton(
                                    icon: Icons.lightbulb_outline_rounded,
                                    label: context.s[K.askMore],
                                    onTap: _openQuestions,
                                  ),
                                _PillButton(
                                  icon: Icons.delete_outline_rounded,
                                  label: context.s[K.askClear],
                                  onTap: _busy ? null : _clearChat,
                                  quiet: true,
                                ),
                              ],
                            ),
                          ),
                        ]
                      : [
                          const SizedBox(height: 14),
                          const _Intro(),
                          const SizedBox(height: 24),
                          _questions(onTopic: (_) {}),
                        ],
                ),
              ),
            ),
            _Composer(
              controller: _input,
              busy: _busy,
              recording: _recording,
              elapsed: _elapsed,
              onSend: _sendText,
              onMic: _toggleRecording,
              onCancelRecording: _cancelRecording,
              onSendRecording: _stopAndSend,
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Top bar and intro ─────────────────────────

/// Compact bar: Back, "Ask", the 991 button and Exit. A hairline under it
/// once the conversation scrolls beneath.
class _AskBar extends StatelessWidget {
  const _AskBar({required this.divider});

  final bool divider;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: divider
                ? EchoColors.line
                : Colors.white.withValues(alpha: 0),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            // Back only when Ask was opened from somewhere (on the home
            // tabs, the tab bar moves around).
            if (ModalRoute.of(context)?.canPop ?? false) ...[
              CircleIconButton(
                icon: Icons.chevron_left_rounded,
                tooltip: s[K.back],
                onPressed: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Semantics(
                header: true,
                // Long names (e.g. "Gaafadhu") shrink rather than cut.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(s[K.tabAsk], style: storySerif(26)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const _CallChip(),
            const SizedBox(width: 8),
            const QuickExitButton(labelled: true),
          ],
        ),
      ),
    );
  }
}

/// Always-visible "☎ 991": opens the help sheet, which can call the police.
class _CallChip extends StatelessWidget {
  const _CallChip();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.s[K.inDanger],
      child: Material(
        color: StoryColors.warnFill,
        shape: const StadiumBorder(
          side: BorderSide(color: StoryColors.warnBorder, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            showHelpSheet(context);
          },
          child: const SizedBox(
            height: 44,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phone_in_talk_rounded,
                    size: 17,
                    color: StoryColors.warnText,
                  ),
                  SizedBox(width: 6),
                  Text(
                    '991',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: StoryColors.warnText,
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

/// Before anything is asked: a greeting, what can be asked, and a light
/// "not a crisis service" line (tap: the help sheet).
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    // Keep "991" with "Call the police:" when the line wraps.
    final notCrisis = s[K.notCrisis].replaceAllMapped(
      RegExp(r'([:፦])\s+991'),
      (m) => '${m[1]}\u00A0991',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s[K.askHello], style: storySerif(30)),
        const SizedBox(height: 6),
        Text(
          s[K.askIntro],
          style: const TextStyle(
            fontSize: 16.5,
            height: 1.4,
            color: EchoColors.inkSoft,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => showHelpSheet(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 17,
                    color: StoryColors.warnText,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    notCrisis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: StoryColors.warnText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Small rounded action under the conversation ("More questions",
/// "Delete this chat").
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.quiet = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Grey outline instead of the plum tint.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? EchoColors.inkSoft.withValues(alpha: 0.5)
        : quiet
        ? EchoColors.inkSoft
        : EchoColors.brand;
    return Material(
      color: quiet ? Colors.white : EchoColors.tint,
      shape: StadiumBorder(
        side: quiet
            ? const BorderSide(color: EchoColors.line, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 9, 13, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Ready questions ─────────────────────────

typedef _Question = ({String text, VoidCallback? onTap});

/// The switch (Common questions | Is there a law?), who answers that set,
/// and its questions not yet asked.
class _Questions extends StatelessWidget {
  const _Questions({
    required this.topic,
    required this.onTopic,
    required this.common,
    required this.law,
  });

  final _Topic topic;
  final ValueChanged<_Topic> onTopic;
  final List<_Question> common;
  final List<_Question> law;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final isLaw = topic == _Topic.law;
    final items = isLaw ? law : common;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopicSwitch(topic: topic, onTopic: onTopic),
        const SizedBox(height: 14),
        _EaseIn(
          key: ValueKey(topic),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The AI's questions say who answers: general information,
              // not legal advice.
              if (isLaw) ...[
                _SourceLine(
                  icon: Icons.auto_awesome_rounded,
                  text: s[K.askAiNote],
                ),
                const SizedBox(height: 14),
              ],
              for (final q in items) ...[
                _QuestionCard(text: q.text, onTap: q.onTap),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Two-part switch on a soft plum track; the chosen side is a white pill.
class _TopicSwitch extends StatelessWidget {
  const _TopicSwitch({required this.topic, required this.onTopic});

  final _Topic topic;
  final ValueChanged<_Topic> onTopic;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EchoColors.tint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _TopicTab(
                label: s[K.askTabCommon],
                selected: topic == _Topic.common,
                onTap: () => onTopic(_Topic.common),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _TopicTab(
                label: s[K.askTabLaw],
                selected: topic == _Topic.law,
                onTap: () => onTopic(_Topic.law),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicTab extends StatelessWidget {
  const _TopicTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? EchoColors.brand : EchoColors.inkSoft;
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: EchoColors.brand.withValues(alpha: selected ? 0.12 : 0),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: selected ? null : onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small grey line: who answers this set of questions.
class _SourceLine extends StatelessWidget {
  const _SourceLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 15, color: EchoColors.inkSoft),
        ),
        const SizedBox(width: 7),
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
    );
  }
}

/// A question you can send, with a small send arrow.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: EchoColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15.5,
                    height: 1.38,
                    fontWeight: FontWeight.w700,
                    color: enabled ? EchoColors.ink : EchoColors.inkSoft,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: EchoColors.tint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_upward_rounded,
                  size: 18,
                  color: enabled ? EchoColors.brand : EchoColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Conversation ─────────────────────────

/// A common question (right, plum) and the team's answer (left).
class _TeamExchange extends StatelessWidget {
  const _TeamExchange({required this.item});

  final AskItem item;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final guide = item.guide;
    return _EaseIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          _MyBubble(text: item.question.of(lang)),
          const SizedBox(height: 14),
          _Answer(
            who: _Who.team,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.answer.of(lang), style: _answerStyle),
                if (guide != null) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, thickness: 1),
                  InkWell(
                    onTap: () => openGuide(context, guide),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 2),
                      child: Row(
                        children: [
                          GuideIcon(guide, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${s[K.readGuide]}: ${guideOf(guide).title.of(lang)}',
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.3,
                                fontWeight: FontWeight.w800,
                                color: EchoColors.brand,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: EchoColors.brand,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A question for the legal assistant (right, plum) and its answer: typing
/// dots while it comes, then the answer with the laws it used, or a warm
/// error with "Try again".
class _AiExchange extends StatelessWidget {
  const _AiExchange({required this.entry, required this.onRetry});

  final _AiEntry entry;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final reply = entry.reply;
    return _EaseIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          _MyBubble(
            text: entry.question.isEmpty
                ? s[K.askVoiceMessage]
                : entry.question,
            voice: entry.voice,
          ),
          const SizedBox(height: 14),
          if (entry.pending)
            const _Answer(who: _Who.ai, child: _Typing())
          else if (entry.error != null)
            _Answer(
              who: _Who.ai,
              warn: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: StoryColors.warnText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          entry.error!,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.4,
                            fontWeight: FontWeight.w700,
                            color: StoryColors.warnText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: onRetry,
                    style: TextButton.styleFrom(
                      foregroundColor: EchoColors.brand,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: buttonText(14, FontWeight.w800),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(s[K.libraryRetry]),
                  ),
                ],
              ),
            )
          else
            _Answer(
              who: _Who.ai,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (reply!.isEmergency) ...[
                    _SafetyBox(text: s[K.askSafety]),
                    const SizedBox(height: 12),
                  ],
                  SelectableText(reply.answer, style: _answerStyle),
                  if (reply.citations.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final c in reply.citations) _LawChip(citation: c),
                      ],
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const _answerStyle = TextStyle(
  fontSize: 15.5,
  height: 1.5,
  fontWeight: FontWeight.w600,
  color: EchoColors.ink,
);

/// The reader's question: right side, plum, a small tail bottom right.
class _MyBubble extends StatelessWidget {
  const _MyBubble({required this.text, this.voice = false});

  final String text;

  /// Sent as a voice message: a small mic before the words.
  final bool voice;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 15.5,
      height: 1.42,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: FractionallySizedBox(
        widthFactor: 0.84,
        alignment: AlignmentDirectional.centerEnd,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF5A2D4E), EchoColors.brand],
              ),
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(22),
                topEnd: Radius.circular(22),
                bottomStart: Radius.circular(22),
                bottomEnd: Radius.circular(6),
              ),
            ),
            child: voice
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.mic_rounded,
                          size: 18,
                          color: Color(0xCCFFFFFF),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(child: Text(text, style: style)),
                    ],
                  )
                : Text(text, style: style),
          ),
        ),
      ),
    );
  }
}

enum _Who { team, ai }

/// An answer on the left: a small avatar and who wrote it ("Our team ·
/// checked by a mentor" or "AI · Ethiopian law"), then the bubble.
class _Answer extends StatelessWidget {
  const _Answer({required this.who, required this.child, this.warn = false});

  final _Who who;
  final Widget child;

  /// Something went wrong: a warm bubble instead of the soft plum one.
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final team = who == _Who.team;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: team ? EchoColors.brand : EchoColors.tint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                team ? Icons.favorite_rounded : Icons.auto_awesome_rounded,
                size: 14,
                color: team ? Colors.white : EchoColors.brand,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                team ? s[K.askTeamBadge] : s[K.askAiBadge],
                style: const TextStyle(
                  fontSize: 12.5,
                  letterSpacing: 0.2,
                  fontWeight: FontWeight.w800,
                  color: EchoColors.brand,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: 0.94,
            alignment: AlignmentDirectional.centerStart,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
                decoration: BoxDecoration(
                  color: warn ? StoryColors.warnFill : EchoColors.mist,
                  border: warn
                      ? null
                      : Border.all(color: EchoColors.line, width: 1.2),
                  borderRadius: const BorderRadiusDirectional.only(
                    topStart: Radius.circular(6),
                    topEnd: Radius.circular(22),
                    bottomStart: Radius.circular(22),
                    bottomEnd: Radius.circular(22),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A law the AI relied on, e.g. "Revised Family Code · 7".
class _LawChip extends StatelessWidget {
  const _LawChip({required this.citation});
  final Citation citation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 6, 11, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: EchoColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.gavel_rounded, size: 14, color: EchoColors.brand),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${citation.law} · ${citation.article}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: EchoColors.brandDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Warm box inside an urgent answer: the police number and "Talk to a
/// person".
class _SafetyBox extends StatelessWidget {
  const _SafetyBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: StoryColors.warnFill,
        border: Border.all(color: StoryColors.warnBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 18,
                color: StoryColors.warnText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w800,
                    color: StoryColors.warnText,
                  ),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => showHelpSheet(context),
            style: TextButton.styleFrom(
              foregroundColor: EchoColors.brand,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: buttonText(14, FontWeight.w800),
            ),
            child: Text(context.s[K.talkToPerson]),
          ),
        ],
      ),
    );
  }
}

/// Fades and lifts something new into view.
class _EaseIn extends StatelessWidget {
  const _EaseIn({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// While the AI is answering: three plum dots rising in turn and "Checking
/// Ethiopian law…". After a while, a note that the first answer can be
/// slow (the server may be waking up).
class _Typing extends StatefulWidget {
  const _Typing();

  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  Timer? _slowTimer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dots = SizedBox(
      height: 20,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Builder(
                builder: (context) {
                  // Each dot lifts during its third of the cycle.
                  final phase = ((_c.value * 3 - i) % 3) / 3;
                  final lift = phase < 1 / 3
                      ? Curves.easeInOut.transform(1 - (phase * 6 - 1).abs())
                      : 0.0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Transform.translate(
                      offset: Offset(0, -4 * lift),
                      child: Opacity(
                        opacity: 0.35 + 0.65 * lift,
                        child: const CircleAvatar(
                          radius: 4,
                          backgroundColor: EchoColors.brand,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
    const note = TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w700,
      color: EchoColors.inkSoft,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dots,
            const SizedBox(width: 10),
            Flexible(child: Text(s[K.askThinking], style: note)),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: AlignmentDirectional.topStart,
          child: _slow
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    s[K.askSlow],
                    style: note.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : const SizedBox(width: 0),
        ),
      ],
    );
  }
}

// ───────────────────────── Composer ─────────────────────────

/// Bottom composer: one rounded field with the mic (or send, once there is
/// text) inside it. While recording it becomes a warm bar with a pulsing
/// dot, the time, Cancel and Send.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.controller,
    required this.busy,
    required this.recording,
    required this.elapsed,
    required this.onSend,
    required this.onMic,
    required this.onCancelRecording,
    required this.onSendRecording,
  });

  final TextEditingController controller;
  final bool busy;
  final bool recording;
  final Duration elapsed;
  final void Function([String?]) onSend;
  final VoidCallback onMic;
  final VoidCallback onCancelRecording;
  final VoidCallback onSendRecording;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: EchoColors.brand.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: widget.recording ? _recordingBar(s) : _inputBar(s),
        ),
      ),
    );
  }

  Widget _recordingBar(S s) {
    final secs = widget.elapsed.inSeconds;
    return Container(
      key: const ValueKey('recording'),
      padding: const EdgeInsets.fromLTRB(18, 4, 4, 4),
      decoration: BoxDecoration(
        color: StoryColors.warnFill,
        border: Border.all(color: StoryColors.warnBorder, width: 1.5),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          const _PulseDot(),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${s[K.askRecording]} ${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: StoryColors.warnText,
              ),
            ),
          ),
          TextButton(
            onPressed: widget.onCancelRecording,
            style: TextButton.styleFrom(
              foregroundColor: StoryColors.warnText,
              textStyle: buttonText(14, FontWeight.w800),
            ),
            child: Text(s[K.askCancel]),
          ),
          const SizedBox(width: 2),
          _RoundButton(
            icon: Icons.arrow_upward_rounded,
            tooltip: s[K.askSend],
            onPressed: widget.onSendRecording,
          ),
        ],
      ),
    );
  }

  Widget _inputBar(S s) {
    const none = InputBorder.none;
    return AnimatedContainer(
      key: const ValueKey('input'),
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 4, 4, 4),
      decoration: BoxDecoration(
        color: _focus.hasFocus ? Colors.white : EchoColors.mist,
        border: Border.all(
          color: _focus.hasFocus ? EchoColors.brand : EchoColors.line,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: !widget.busy,
              minLines: 1,
              maxLines: 5,
              maxLength: 4000,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => widget.onSend(),
              style: const TextStyle(
                fontSize: 15.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: EchoColors.ink,
              ),
              decoration: InputDecoration(
                hintText: s[K.askAiHint],
                hintMaxLines: 1,
                hintStyle: const TextStyle(
                  color: EchoColors.inkSoft,
                  fontWeight: FontWeight.w600,
                ),
                counterText: '',
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: none,
                enabledBorder: none,
                focusedBorder: none,
                disabledBorder: none,
              ),
            ),
          ),
          const SizedBox(width: 6),
          ValueListenableBuilder(
            valueListenable: widget.controller,
            builder: (_, value, _) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              // Fade with a slight grow: the new button can be tapped at once.
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(
                  scale: Tween(begin: 0.7, end: 1.0).animate(a),
                  child: child,
                ),
              ),
              child: value.text.trim().isEmpty
                  ? _RoundButton(
                      key: const ValueKey('mic'),
                      icon: Icons.mic_rounded,
                      tooltip: s[K.askRecord],
                      onPressed: widget.busy ? null : widget.onMic,
                      soft: true,
                    )
                  : _RoundButton(
                      key: const ValueKey('send'),
                      icon: Icons.arrow_upward_rounded,
                      tooltip: s[K.askSend],
                      onPressed: widget.busy ? null : () => widget.onSend(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Recording dot: orange, gently pulsing.
class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_c),
      child: Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: EchoColors.orange,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// 44 px round button: plum (send) or soft plum tint (mic).
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.soft = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: !enabled
            ? EchoColors.tint
            : (soft ? EchoColors.tint : EchoColors.brand),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 22,
              color: !enabled
                  ? EchoColors.inkSoft
                  : (soft ? EchoColors.brand : Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
