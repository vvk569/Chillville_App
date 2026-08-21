import 'package:flutter/material.dart';

/// Instant push with no animation, for screens pushed via a plain
/// [Navigator] (e.g. the Admin section) — matches the app-wide no-transition
/// behavior used for go_router routes (lib/router.dart).
Route<T> instantRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) =>
          builder(context),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
