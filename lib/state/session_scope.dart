import 'package:flutter/widgets.dart';

import '../l10n/strings.dart';
import 'session.dart';

/// Makes the [Session] available to every screen.
class SessionScope extends InheritedNotifier<Session> {
  const SessionScope({
    super.key,
    required Session session,
    required super.child,
  }) : super(notifier: session);

  /// Reads the session and rebuilds the caller when it changes.
  static Session of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  /// Reads the session without subscribing (for callbacks).
  static Session read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}

extension SessionContext on BuildContext {
  Session get session => SessionScope.of(this);

  /// UI strings in the current language: `context.s[K.next]`.
  S get s => S(SessionScope.of(this).lang);
}
