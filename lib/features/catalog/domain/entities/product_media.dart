import 'package:equatable/equatable.dart';

/// One product photo. Until approved photography is uploaded (T-040), only
/// [placeholderLabel] is set and the app shows a branded placeholder.
class ProductMedia extends Equatable {
  const ProductMedia({required this.placeholderLabel, this.url, this.altText});

  final String placeholderLabel;
  final String? url;
  final String? altText;

  @override
  List<Object?> get props => [placeholderLabel, url, altText];
}
