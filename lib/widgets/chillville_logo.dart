import 'package:flutter/material.dart';

// ─── Public API ───────────────────────────────────────────────────────────────

/// Visual variants of the Chillville logo.
enum LogoVariant {
  /// Full branded logo — used on the Home screen header.
  full,
  /// Compact logo for app-bar titles.
  compact,
}

/// Displays the actual Chillville store sign as the app logo.
class ChillvilleLogo extends StatelessWidget {
  const ChillvilleLogo({
    super.key,
    this.variant = LogoVariant.full,
  });

  final LogoVariant variant;

  @override
  Widget build(BuildContext context) {
    // The sign image has the wordmark in the top portion.
    // We crop to roughly the top 42% so we only show the sign board.
    final double height = variant == LogoVariant.full ? 72 : 36;

    return SizedBox(
      height: height,
      child: Image.asset(
        'assets/images/chillville_logo.png',
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
      ),
    );
  }
}
