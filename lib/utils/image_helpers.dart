import 'package:flutter/material.dart';

/// Caps image decode resolution to what's actually displayed, so large
/// source images don't stall the frame while decoding.
int cacheDimension(BuildContext context, double logicalSize) =>
    (logicalSize * MediaQuery.devicePixelRatioOf(context)).round();
