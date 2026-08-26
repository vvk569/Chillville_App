import 'package:cloud_firestore/cloud_firestore.dart';
import 'category.dart';

// Sentinel used by copyWith to distinguish "not passed" from explicit null.
const _kImageSentinel = Object();

class MenuItem {
  final String id;
  final CategorySlug categorySlug;
  final String name;
  final String description;
  final int priceInCents;
  final String emoji;
  final bool popular;
  /// Asset path ('assets/images/…') OR absolute file path for admin-picked photos.
  final String? imagePath;
  final bool isAvailable;
  /// Optional grouping within a category, e.g. 'Cookies' under Bakery.
  final String? subcategory;
  /// Optional finer grouping within a subcategory's own screen,
  /// e.g. 'Regular Cookies' vs 'Chillville Royale' under Bakery > Cookies.
  final String? subSection;

  const MenuItem({
    required this.id,
    required this.categorySlug,
    required this.name,
    required this.description,
    required this.priceInCents,
    required this.emoji,
    this.popular = false,
    this.imagePath,
    this.isAvailable = true,
    this.subcategory,
    this.subSection,
  });

  MenuItem copyWith({
    CategorySlug? categorySlug,
    String? name,
    String? description,
    int? priceInCents,
    String? emoji,
    bool? popular,
    Object? imagePath = _kImageSentinel,
    bool? isAvailable,
    String? subcategory,
    String? subSection,
  }) {
    return MenuItem(
      id: id,
      categorySlug: categorySlug ?? this.categorySlug,
      name: name ?? this.name,
      description: description ?? this.description,
      priceInCents: priceInCents ?? this.priceInCents,
      emoji: emoji ?? this.emoji,
      popular: popular ?? this.popular,
      imagePath: identical(imagePath, _kImageSentinel)
          ? this.imagePath
          : imagePath as String?,
      isAvailable: isAvailable ?? this.isAvailable,
      subcategory: subcategory ?? this.subcategory,
      subSection: subSection ?? this.subSection,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'categorySlug': categorySlug.slug,
        'name': name,
        'description': description,
        'priceInCents': priceInCents,
        'emoji': emoji,
        'popular': popular,
        'imagePath': imagePath,
        'isAvailable': isAvailable,
        'subcategory': subcategory,
        'subSection': subSection,
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        categorySlug: CategorySlug.values.firstWhere(
          (s) => s.slug == json['categorySlug'],
          orElse: () => CategorySlug.boba,
        ),
        name: json['name'] as String,
        description: json['description'] as String,
        priceInCents: json['priceInCents'] as int,
        emoji: json['emoji'] as String,
        popular: json['popular'] as bool? ?? false,
        imagePath: json['imagePath'] as String?,
        isAvailable: json['isAvailable'] as bool? ?? true,
        subcategory: json['subcategory'] as String?,
        subSection: json['subSection'] as String?,
      );

  Map<String, dynamic> toFirestore() => toJson();

  factory MenuItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuItem.fromJson({'id': doc.id, ...data});
  }
}
