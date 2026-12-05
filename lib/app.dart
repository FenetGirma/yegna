import 'package:flutter/material.dart';

import 'state/session.dart';
import 'state/session_scope.dart';
import 'ui/screens/home_shell.dart';
import 'ui/theme.dart';

class EchoApp extends StatefulWidget {
  const EchoApp({super.key});

  @override
  State<EchoApp> createState() => _EchoAppState();
}

class _EchoAppState extends State<EchoApp> {
  final _session = Session();

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: _session,
      child: MaterialApp(
        title: 'Yegna',
        debugShowCheckedModeBanner: false,
        theme: echoTheme(),
        builder: (context, child) => _PhoneFrame(child: child!),
        // Mode picker every time the app opens.
        home: const HomeShell(),
      ),
    );
  }
}

/// On wide screens (web, desktop) shows the app in a phone-sized rounded
/// frame on a near-black page with a soft plum glow behind it. On phones
/// it does nothing.
class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  static const _maxWidth = 440.0;
  static const _maxHeight = 920.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width < 600) return child;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          radius: 0.9,
          colors: [EchoColors.pageGlow, EchoColors.page],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: _maxWidth,
              maxHeight: _maxHeight,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(36),
                // On the dark page: a deep shadow, no light border.
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 50,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: LayoutBuilder(
                  builder: (context, constraints) => MediaQuery(
                    data: media.copyWith(
                      size: constraints.biggest,
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                    ),
                    child: child,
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
