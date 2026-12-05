import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/quick_exit_button.dart';

/// The PIN for the pitch demo. A real release would let each person
/// create their own PIN and keep only a scrambled copy; this demo saves
/// nothing.
const kDemoPin = '1234';

/// Adult mode opens behind a PIN: the number pad first, then [child], in
/// the same screen, so Back from the pad returns to "Who is this for
/// today?".
class AdultPinGate extends StatefulWidget {
  const AdultPinGate({super.key, required this.child});

  final Widget child;

  @override
  State<AdultPinGate> createState() => _AdultPinGateState();
}

class _AdultPinGateState extends State<AdultPinGate> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: _open
          ? KeyedSubtree(key: const ValueKey('open'), child: widget.child)
          : _PinPad(
              key: const ValueKey('pad'),
              onUnlocked: () => setState(() => _open = true),
            ),
    );
  }
}

/// A lock, "Enter your PIN", four dots and a big number pad. A wrong PIN
/// shakes the dots. On a computer the PIN can be typed too.
class _PinPad extends StatefulWidget {
  const _PinPad({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<_PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<_PinPad> with SingleTickerProviderStateMixin {
  static int get _length => kDemoPin.length;

  String _entered = '';
  bool _wrong = false;
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _press(String digit) {
    if (_entered.length >= _length || _shake.isAnimating) return;
    HapticFeedback.selectionClick();
    setState(() {
      _entered += digit;
      _wrong = false;
    });
    if (_entered.length == _length) _check();
  }

  void _delete() {
    if (_entered.isEmpty || _shake.isAnimating) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  void _check() {
    if (_entered == kDemoPin) {
      HapticFeedback.mediumImpact();
      widget.onUnlocked();
      return;
    }
    HapticFeedback.heavyImpact();
    setState(() => _wrong = true);
    _shake.forward(from: 0).then((_) {
      if (mounted) setState(() => _entered = '');
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final ch = event.character;
    if (ch != null && ch.length == 1 && '0123456789'.contains(ch)) {
      _press(ch);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _delete();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      backgroundColor: EchoColors.background,
      body: SafeArea(
        child: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: s[K.back],
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const Spacer(),
                    const QuickExitButton(labelled: true),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            color: EchoColors.tint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_rounded,
                            size: 34,
                            color: EchoColors.brand,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Semantics(
                          header: true,
                          child: Text(
                            s[K.pinTitle],
                            textAlign: TextAlign.center,
                            style: storySerif(28),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s[K.pinSubtitle],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: EchoColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Pitch demo: the PIN, big and bright, so anyone
                        // can try it.
                        _DemoPin(label: s[K.pinDemoLabel], pin: kDemoPin),
                        const SizedBox(height: 22),
                        _Dots(
                          filled: _entered.length,
                          total: _length,
                          wrong: _wrong,
                          shake: _shake,
                        ),
                        SizedBox(
                          height: 38,
                          child: Center(
                            child: AnimatedOpacity(
                              opacity: _wrong ? 1 : 0,
                              duration: const Duration(milliseconds: 160),
                              child: Text(
                                s[K.pinWrong],
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: StoryColors.warnText,
                                ),
                              ),
                            ),
                          ),
                        ),
                        _Keypad(onDigit: _press, onDelete: _delete),
                      ],
                    ),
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

/// "DEMO PIN  1 2 3 4" on a soft plum card with a key.
class _DemoPin extends StatelessWidget {
  const _DemoPin({required this.label, required this.pin});

  final String label;
  final String pin;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $pin',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 20, 10),
        decoration: BoxDecoration(
          color: EchoColors.tint,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: EchoColors.brand, width: 2),
          boxShadow: [
            BoxShadow(
              color: EchoColors.brand.withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: EchoColors.brand,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.key_rounded,
                size: 22,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3,
                    color: EchoColors.brand,
                  ),
                ),
                Text(
                  pin.split('').join(' '),
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                    color: EchoColors.ink,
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

/// One dot per digit: plum when entered, warm orange when the PIN was
/// wrong (and the row shakes).
class _Dots extends StatelessWidget {
  const _Dots({
    required this.filled,
    required this.total,
    required this.wrong,
    required this.shake,
  });

  final int filled;
  final int total;
  final bool wrong;
  final Animation<double> shake;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$filled / $total',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: shake,
        builder: (context, child) {
          final t = shake.value;
          final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 18),
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled
                      ? (wrong ? EchoColors.orange : EchoColors.brand)
                      : Colors.transparent,
                  border: Border.all(
                    color: wrong ? EchoColors.orange : EchoColors.brand,
                    width: 2,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 1–9, then 0 and delete: big round keys.
class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onDelete});

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  static const _size = 74.0;

  @override
  Widget build(BuildContext context) {
    Widget digit(String d) => Material(
      color: Colors.white,
      shape: const CircleBorder(
        side: BorderSide(color: EchoColors.line, width: 1.5),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => onDigit(d),
        child: SizedBox.square(
          dimension: _size,
          child: Center(
            child: Text(
              d,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: EchoColors.ink,
              ),
            ),
          ),
        ),
      ),
    );

    final delete = SizedBox.square(
      dimension: _size,
      child: IconButton(
        onPressed: onDelete,
        tooltip: context.s[K.pinDelete],
        icon: const Icon(Icons.backspace_outlined, size: 26),
        color: EchoColors.brand,
      ),
    );

    Widget row(List<Widget> keys) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: 20),
          keys[i],
        ],
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row([digit('1'), digit('2'), digit('3')]),
        const SizedBox(height: 14),
        row([digit('4'), digit('5'), digit('6')]),
        const SizedBox(height: 14),
        row([digit('7'), digit('8'), digit('9')]),
        const SizedBox(height: 14),
        row([const SizedBox.square(dimension: _size), digit('0'), delete]),
      ],
    );
  }
}
