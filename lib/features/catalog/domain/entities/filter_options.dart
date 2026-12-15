import 'package:equatable/equatable.dart';

/// A vendor as offered in the filter sheet.
class VendorOption extends Equatable {
  const VendorOption({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Choices the filter sheet offers for a product list, drawn from the
/// products in scope so no choice leads to an empty list on its own.
class FilterOptions extends Equatable {
  const FilterOptions({
    required this.fabrics,
    required this.colours,
    required this.vendors,
    required this.minPricePaise,
    required this.maxPricePaise,
  });

  static const empty = FilterOptions(
    fabrics: [],
    colours: [],
    vendors: [],
    minPricePaise: 0,
    maxPricePaise: 0,
  );

  final List<String> fabrics;
  final List<String> colours;
  final List<VendorOption> vendors;
  final int minPricePaise;
  final int maxPricePaise;

  @override
  List<Object?> get props => [
    fabrics,
    colours,
    vendors,
    minPricePaise,
    maxPricePaise,
  ];
}
