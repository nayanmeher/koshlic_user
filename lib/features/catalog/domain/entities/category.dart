import 'package:equatable/equatable.dart';

/// A node in the category tree. Top-level categories have no [parentId].
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.imagePlaceholderLabel,
    this.parentId,
    this.description,
    this.imageUrl,
    this.sortOrder = 0,
  });

  final String id;
  final String? parentId;
  final String name;
  final String slug;
  final String? description;
  final String imagePlaceholderLabel;
  final String? imageUrl;
  final int sortOrder;

  bool get isTopLevel => parentId == null;

  @override
  List<Object?> get props => [
    id,
    parentId,
    name,
    slug,
    description,
    imagePlaceholderLabel,
    imageUrl,
    sortOrder,
  ];
}
