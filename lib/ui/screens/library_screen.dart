import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ask/library_api.dart';
import '../../l10n/strings.dart';
import '../../state/session_scope.dart';
import '../story/story_parts.dart';
import '../theme.dart';
import '../widgets/adult_page_header.dart';

/// Adult tab "Library": the Ethiopian laws and research reports uploaded to
/// the backend, the same documents the Ask assistant answers from. Laws come
/// first as plum "book" covers, reports follow as warm peach covers. Tapping
/// a card opens the PDF in the browser's viewer.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.api});

  /// Injectable for tests.
  final LibraryApi? api;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final LibraryApi _api = widget.api ?? LibraryApi();
  late Future<List<LibraryDoc>> _docs = _api.list();

  Future<void> _reload() async {
    final next = _api.list();
    setState(() {
      _docs = next;
    });
    await next.catchError((_) => <LibraryDoc>[]);
  }

  Future<void> _open(LibraryDoc doc) async {
    HapticFeedback.selectionClick();
    final ok = await launchUrl(doc.url, webOnlyWindowName: '_blank');
    if (!ok && mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(context.s[K.libraryError])));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: EchoColors.brand,
          onRefresh: _reload,
          child: FutureBuilder<List<LibraryDoc>>(
            future: _docs,
            builder: (context, snap) {
              final children = <Widget>[
                AdultPageHeader(
                  title: s[K.tabLibrary],
                  subtitle: s[K.librarySubtitle],
                ),
                const SizedBox(height: 22),
              ];
              if (snap.connectionState != ConnectionState.done) {
                children.addAll([
                  for (var i = 0; i < 3; i++) const _SkeletonCard(),
                ]);
              } else if (snap.hasError) {
                children.add(_ErrorBox(onRetry: _reload));
              } else if (snap.data!.isEmpty) {
                children.add(_Empty(text: s[K.libraryEmpty]));
              } else {
                final laws = snap.data!.where((d) => d.isLaw).toList();
                final reports = snap.data!.where((d) => !d.isLaw).toList();
                if (laws.isNotEmpty) {
                  children.addAll(_section(s[K.libraryLaws], laws));
                }
                if (reports.isNotEmpty) {
                  if (laws.isNotEmpty) children.add(const SizedBox(height: 14));
                  children.addAll(_section(s[K.libraryReports], reports));
                }
                children.addAll([
                  const SizedBox(height: 6),
                  const _BrowserNote(),
                ]);
              }
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: children,
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _section(String title, List<LibraryDoc> docs) => [
    Row(
      children: [
        Text(title, style: storySerif(20)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: const ShapeDecoration(
            color: EchoColors.tint,
            shape: StadiumBorder(),
          ),
          child: Text(
            '${docs.length}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: EchoColors.brand,
            ),
          ),
        ),
      ],
    ),
    const SizedBox(height: 12),
    for (final d in docs) ...[
      _DocCard(doc: d, onOpen: () => _open(d)),
      const SizedBox(height: 12),
    ],
  ];
}

/// One document: a small "book cover" on the left, details on the right.
class _DocCard extends StatelessWidget {
  const _DocCard({required this.doc, required this.onOpen});

  final LibraryDoc doc;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final lang = context.session.lang;
    final meta = [
      if (doc.pages != null) s.fmt(K.libraryPages, {'n': doc.pages!}),
      ?doc.sizeLabel,
    ].join(' · ');

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: EchoColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Cover(doc: doc),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _KindPill(isLaw: doc.isLaw, year: doc.year),
                    const SizedBox(height: 8),
                    Text(doc.titleIn(lang), style: storySerif(17)),
                    const SizedBox(height: 6),
                    Text(
                      doc.descriptionIn(lang),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: EchoColors.inkSoft,
                      ),
                    ),
                    if (doc.source.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        doc.source,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: EchoColors.inkSoft,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            meta,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: EchoColors.inkSoft,
                            ),
                          ),
                        ),
                        _ReadButton(label: s[K.libraryOpen], onTap: onOpen),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 64 × 88 cover: plum with a gavel for laws, warm peach with a chart for
/// reports, with a thin "spine" on the left like a book.
class _Cover extends StatelessWidget {
  const _Cover({required this.doc});
  final LibraryDoc doc;

  @override
  Widget build(BuildContext context) {
    final law = doc.isLaw;
    return Container(
      width: 64,
      height: 88,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: law
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [EchoColors.brand, EchoColors.brandDark],
              )
            : null,
        color: law ? null : EchoColors.peach,
        boxShadow: [
          BoxShadow(
            color: (law ? EchoColors.brand : EchoColors.orange).withValues(
              alpha: 0.18,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 6,
            top: 0,
            bottom: 0,
            child: Container(
              width: 2,
              color: (law ? Colors.white : EchoColors.orange).withValues(
                alpha: 0.35,
              ),
            ),
          ),
          Center(
            child: Icon(
              law ? Icons.gavel_rounded : Icons.insights_rounded,
              size: 28,
              color: law ? Colors.white : EchoColors.orange,
            ),
          ),
          if (doc.year != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 8,
              child: Text(
                '${doc.year}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: law
                      ? Colors.white.withValues(alpha: 0.85)
                      : EchoColors.orange,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KindPill extends StatelessWidget {
  const _KindPill({required this.isLaw, this.year});
  final bool isLaw;
  final int? year;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: ShapeDecoration(
        color: isLaw ? EchoColors.tint : EchoColors.peach,
        shape: const StadiumBorder(),
      ),
      child: Text(
        isLaw ? s[K.libraryLawBadge] : s[K.libraryReportBadge],
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: isLaw ? EchoColors.brand : StoryColors.warnText,
        ),
      ),
    );
  }
}

class _ReadButton extends StatelessWidget {
  const _ReadButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EchoColors.brand,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.open_in_new_rounded,
                size: 15,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft placeholder card while the list loads.
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: EchoColors.tint,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EchoColors.mist,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: EchoColors.line, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(64, 88),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(48, 16),
                const SizedBox(height: 10),
                bar(double.infinity, 18),
                const SizedBox(height: 8),
                bar(double.infinity, 12),
                const SizedBox(height: 6),
                bar(140, 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: StoryColors.warnFill,
        border: Border.all(color: StoryColors.warnBorder),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 20,
                color: StoryColors.warnText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s[K.libraryError],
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
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: onRetry,
              child: Text(s[K.libraryRetry]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(
            Icons.local_library_outlined,
            size: 40,
            color: EchoColors.line,
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: EchoColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

/// Privacy note: PDFs open in the browser, so they can show in its history.
class _BrowserNote extends StatelessWidget {
  const _BrowserNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.lock_outline_rounded,
            size: 15,
            color: EchoColors.inkSoft,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.s[K.libraryBrowserNote],
            style: const TextStyle(
              fontSize: 12.5,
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
