import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../theme.dart';
import 'ask_screen.dart';
import 'library_screen.dart';
import 'mode_picker_screen.dart';
import 'resources_screen.dart';
import 'studio_screen.dart';

/// The app's home: five tabs, Home · Ask · Resources · Library · Studio.
///
/// Home is "Choose a Mode" (Kids or Adult). Ask, Resources and
/// Library are one tap away for anyone, without the Adult PIN, so help is
/// never locked. Choosing Kids or Adult opens that mode full screen, above
/// the tab bar (Adult behind its PIN), and so does anything opened from a
/// tab (a guide).
///
/// Each tab keeps its place (scroll, questions asked) while you switch. A
/// tab is only built the first time it is opened, so nothing is fetched
/// from the internet until the reader goes there. The phone's back gesture
/// on another tab returns to Home.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final Set<int> _opened = {0};

  static const _pages = [
    ModePickerScreen(),
    AskScreen(),
    ResourcesScreen(),
    LibraryScreen(),
    StudioScreen(),
  ];

  void _select(int i) {
    if (i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() {
      _tab = i;
      _opened.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            for (var i = 0; i < _pages.length; i++)
              _opened.contains(i) ? _pages[i] : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: _HomeTabBar(selected: _tab, onSelect: _select),
      ),
    );
  }
}

/// White bar with a hairline on top. The selected tab gets a soft plum
/// pill behind a filled icon; the others are plain outlines. Labels are
/// neutral words, so a glance at the screen gives nothing away.
class _HomeTabBar extends StatelessWidget {
  const _HomeTabBar({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: EchoColors.line)),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 66,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: EchoColors.tint,
          indicatorShape: const StadiumBorder(),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              size: 24,
              color: states.contains(WidgetState.selected)
                  ? EchoColors.brand
                  : EchoColors.inkSoft,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontFamily: EchoFonts.body,
              fontFamilyFallback: EchoFonts.fallback,
              fontSize: 12.5,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w900
                  : FontWeight.w700,
              color: states.contains(WidgetState.selected)
                  ? EchoColors.brand
                  : EchoColors.inkSoft,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: onSelect,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: s[K.home],
            ),
            NavigationDestination(
              icon: const Icon(Icons.forum_outlined),
              selectedIcon: const Icon(Icons.forum_rounded),
              label: s[K.tabAsk],
            ),
            NavigationDestination(
              icon: const Icon(Icons.collections_bookmark_outlined),
              selectedIcon: const Icon(Icons.collections_bookmark_rounded),
              label: s[K.tabResources],
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_library_outlined),
              selectedIcon: const Icon(Icons.local_library_rounded),
              label: s[K.tabLibrary],
            ),
            NavigationDestination(
              icon: const Icon(Icons.palette_outlined),
              selectedIcon: const Icon(Icons.palette_rounded),
              label: s[K.tabStudio],
            ),
          ],
        ),
      ),
    );
  }
}
