import 'package:equatable/equatable.dart';

/// A curated, time-bound selection such as a festive or wedding edit.
class SeasonalEdit extends Equatable {
  const SeasonalEdit({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePlaceholderLabel,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String description;
  final String imagePlaceholderLabel;
  final String? imageUrl;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    imagePlaceholderLabel,
    imageUrl,
  ];
}
