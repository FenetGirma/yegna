import 'package:flutter/material.dart';

import '../theme.dart';

/// Round outlined icon button (stop, pause, sound, language, back).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: EchoColors.brand,
        backgroundColor: Colors.white,
        fixedSize: const Size.square(44),
        side: const BorderSide(color: EchoColors.line, width: 1.5),
      ),
    );
  }
}

/// Small lavender pill, e.g. "1 / 4" or "Chapter 1".
class StepPill extends StatelessWidget {
  const StepPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: const ShapeDecoration(
        color: EchoColors.tint,
        shape: StadiumBorder(),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: EchoColors.brand,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    );
  }
}

/// Centred screen title with the short orange underline.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const UnderlineBar(),
        ],
      ),
    );
  }
}

class UnderlineBar extends StatelessWidget {
  const UnderlineBar({super.key, this.width = 96});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: EchoColors.orange,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// Soft lavender note with an icon.
class InfoBanner extends StatelessWidget {
  const InfoBanner(
    this.text, {
    super.key,
    this.icon = Icons.info_outline_rounded,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EchoColors.tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: EchoColors.brand, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: EchoColors.brandDark, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Framed illustration. Shows [image] (an asset path) when given, otherwise
/// a soft placeholder until the artwork is added.
class Illustration extends StatelessWidget {
  const Illustration({
    super.key,
    this.image,
    this.label,
    this.icon = Icons.image_rounded,
    this.aspectRatio = 1.2,
    this.alignment = Alignment.center,
  });

  final String? image;

  /// Screen-reader description of the picture.
  final String? label;
  final IconData icon;
  final double aspectRatio;

  /// Which part of the picture to keep when it is cropped to [aspectRatio].
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final placeholder = _IllustrationPlaceholder(icon: icon);
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: EchoColors.mist,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: EchoColors.line, width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: image == null
                ? placeholder
                : Image.asset(
                    image!,
                    fit: BoxFit.cover,
                    alignment: alignment,
                    errorBuilder: (_, _, _) => placeholder,
                  ),
          ),
        ),
      ),
    );
  }
}

class _IllustrationPlaceholder extends StatelessWidget {
  const _IllustrationPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [EchoColors.peach, EchoColors.tint],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 56,
          color: EchoColors.brand.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

/// Bottom button row pinned to the screen edge, as in the mockup:
/// optional secondary (outlined) on the left, primary (filled) on the right.
class BottomActions extends StatelessWidget {
  const BottomActions({
    super.key,
    required this.primary,
    this.secondary,
    this.footnote,
  });

  final Widget primary;
  final Widget? secondary;

  /// Small centred line under the buttons.
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, footnote == null ? 16 : 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (secondary != null) ...[
                  Expanded(child: secondary!),
                  const SizedBox(width: 12),
                ],
                Expanded(child: primary),
              ],
            ),
            if (footnote != null) ...[
              const SizedBox(height: 10),
              Text(
                footnote!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: EchoColors.inkSoft,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
