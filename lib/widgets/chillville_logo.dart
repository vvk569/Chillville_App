import 'package:flutter/material.dart';
import '../utils/image_helpers.dart';

// ─── Public API ───────────────────────────────────────────────────────────────

/// Visual variants of the Chillville logo.
enum LogoVariant {
  /// Full-size logo — used on the Home screen header.
  full,
  /// Compact logo for app-bar titles.
  compact,
}

/// Displays the Chillville wordmark logo.
class ChillvilleLogo extends StatelessWidget {
  const ChillvilleLogo({
    super.key,
    this.variant = LogoVariant.full,
  });

  final LogoVariant variant;

  @override
  Widget build(BuildContext context) {
    final double height = variant == LogoVariant.full ? 72 : 36;
    // Source logo is ~2.64:1 (wordmark), so this bounds the max width too.
    final double width = height * 2.64;

    return SizedBox(
      height: height,
      width: width,
      child: Image.asset(
        'assets/images/chillville_logo.png',
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        cacheHeight: cacheDimension(context, height),
      ),
    );
  }
}
