import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../providers/admin_provider.dart';

/// Resolves a menu item's image in priority order:
///   1. AdminProvider custom override (file path)
///   2. item.imagePath starting with 'assets/' → Image.asset
///   3. item.imagePath as absolute file path → Image.file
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
    return Consumer<AdminProvider>(
      builder: (context, admin, _) {
        final customPath = admin.customPath(item.id);
        final Widget imageChild;

        if (customPath != null) {
          // Admin photo override
          imageChild = Image.file(
            File(customPath),
            width: size,
            height: size,
            fit: fit,
            errorBuilder: (context, error, stack) =>
                _emoji(item.emoji, size),
          );
        } else if (item.imagePath != null &&
            item.imagePath!.startsWith('assets/')) {
          // Bundled asset image
          imageChild = Image.asset(
            item.imagePath!,
            width: size,
            height: size,
            fit: fit,
            errorBuilder: (context, error, stack) =>
                _emoji(item.emoji, size),
          );
        } else if (item.imagePath != null) {
          // Absolute file path (admin-created item photo)
          imageChild = Image.file(
            File(item.imagePath!),
            width: size,
            height: size,
            fit: fit,
            errorBuilder: (context, error, stack) =>
                _emoji(item.emoji, size),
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
      },
    );
  }

  static Widget _emoji(String emoji, double size) =>
      Text(emoji, style: TextStyle(fontSize: size * 0.47));
}
