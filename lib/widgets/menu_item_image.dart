import 'dart:io';
import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../utils/image_helpers.dart';

/// Resolves a menu item's image:
///   1. imagePath starting with 'https://' → Image.network (Firebase Storage)
///   2. imagePath starting with 'assets/'  → Image.asset
///   3. imagePath as absolute file path    → Image.file
///   4. Emoji text fallback
class MenuItemImage extends StatelessWidget {
  final MenuItem item;
  final double size;
  final BorderRadius borderRadius;
  final Color backgroundColor;
  final BoxFit fit;

  const MenuItemImage({
    super.key,
    required this.item,
    required this.size,
    this.borderRadius = BorderRadius.zero,
    this.backgroundColor = const Color(0xFFEEEEEE),
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final Widget imageChild;
    final path = item.imagePath;
    final cacheDim = cacheDimension(context, size);

    if (path != null && path.startsWith('https://')) {
      imageChild = Image.network(
        path,
        width: size,
        height: size,
        fit: fit,
        cacheWidth: cacheDim,
        cacheHeight: cacheDim,
        errorBuilder: (context, error, stackTrace) => _emoji(item.emoji, size),
      );
    } else if (path != null && path.startsWith('assets/')) {
      imageChild = Image.asset(
        path,
        width: size,
        height: size,
        fit: fit,
        cacheWidth: cacheDim,
        cacheHeight: cacheDim,
        errorBuilder: (context, error, stackTrace) => _emoji(item.emoji, size),
      );
    } else if (path != null) {
      imageChild = Image.file(
        File(path),
        width: size,
        height: size,
        fit: fit,
        cacheWidth: cacheDim,
        cacheHeight: cacheDim,
        errorBuilder: (context, error, stackTrace) => _emoji(item.emoji, size),
      );
    } else {
      imageChild = _emoji(item.emoji, size);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      clipBehavior: Clip.hardEdge,
      alignment: Alignment.center,
      child: imageChild,
    );
  }

  static Widget _emoji(String emoji, double size) =>
      Text(emoji, style: TextStyle(fontSize: size * 0.47));
}
