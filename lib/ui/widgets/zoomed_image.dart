import 'package:flutter/material.dart';

import '../theme.dart';

/// Shows part of a square picture enlarged: it is drawn [zoom] times the
/// box's longer side, and [focus] picks which part of it fills the box.
/// Used to frame a face and keep things like speech bubbles out of view.
class ZoomedImage extends StatelessWidget {
  const ZoomedImage({
    super.key,
    required this.asset,
    required this.zoom,
    required this.focus,
  });

  final String asset;
  final double zoom;
  final Alignment focus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final side =
            (box.maxWidth > box.maxHeight ? box.maxWidth : box.maxHeight) *
            zoom;
        return ClipRect(
          child: OverflowBox(
            minWidth: side,
            maxWidth: side,
            minHeight: side,
            maxHeight: side,
            alignment: focus,
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: EchoColors.tint),
            ),
          ),
        );
      },
    );
  }
}
