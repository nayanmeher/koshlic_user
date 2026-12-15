import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/filter_options.dart';
import '../../../catalog/domain/entities/product_query.dart';

/// Bottom sheet for price, fabric, colour and vendor filters. Edits a draft
/// and pops with the new [ProductFilter] when the customer applies it.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.options, required this.initial});

  final FilterOptions options;
  final ProductFilter initial;

  static Future<ProductFilter?> show(
    BuildContext context, {
    required FilterOptions options,
    required ProductFilter current,
  }) => showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FilterSheet(options: options, initial: current),
  );

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  /// Price slider steps, in paise (₹100).
  static const int _step = 10000;

  late RangeValues _price;
  late Set<String> _fabrics;
  late Set<String> _colours;
  late Set<String> _vendorIds;

  int get _min => (widget.options.minPricePaise ~/ _step) * _step;

  int get _max {
    final max = widget.options.maxPricePaise;
    final rounded = (max + _step - 1) ~/ _step * _step;
    return rounded <= _min ? _min + _step : rounded;
  }

  bool get _hasPriceRange =>
      widget.options.maxPricePaise > widget.options.minPricePaise;

  @override
  void initState() {
    super.initState();
    _reset(widget.initial);
  }

  void _reset(ProductFilter filter) {
    _price = RangeValues(
      (filter.minPricePaise ?? _min).clamp(_min, _max).toDouble(),
      (filter.maxPricePaise ?? _max).clamp(_min, _max).toDouble(),
    );
    _fabrics = {...filter.fabrics};
    _colours = {...filter.colours};
    _vendorIds = {...filter.vendorIds};
  }

  ProductFilter _build() {
    final start = _price.start.round();
    final end = _price.end.round();
    return ProductFilter(
      minPricePaise: start > _min ? start : null,
      maxPricePaise: end < _max ? end : null,
      fabrics: _fabrics,
      colours: _colours,
      vendorIds: _vendorIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Filters', style: AppTypography.headlineSmall),
                  ),
                  AppButton.text(
                    label: 'Clear all',
                    onPressed: () =>
                        setState(() => _reset(const ProductFilter())),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  if (_hasPriceRange) ...[
                    _GroupTitle(
                      'Price',
                      trailing:
                          '${PriceFormatter.format(_price.start.round())} – '
                          '${PriceFormatter.format(_price.end.round())}',
                    ),
                    RangeSlider(
                      values: _price,
                      min: _min.toDouble(),
                      max: _max.toDouble(),
                      divisions: (_max - _min) ~/ _step,
                      activeColor: AppColors.maroon,
                      inactiveColor: AppColors.divider,
                      onChanged: (values) => setState(() => _price = values),
                    ),
                  ],
                  if (options.fabrics.isNotEmpty) ...[
                    const _GroupTitle('Fabric'),
                    _ChipGroup(
                      children: [
                        for (final fabric in options.fabrics)
                          FilterChip(
                            label: Text(fabric),
                            selected: _fabrics.contains(fabric),
                            onSelected: (on) => setState(
                              () => on
                                  ? _fabrics.add(fabric)
                                  : _fabrics.remove(fabric),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (options.colours.isNotEmpty) ...[
                    const _GroupTitle('Colour'),
                    _ChipGroup(
                      children: [
                        for (final colour in options.colours)
                          FilterChip(
                            avatar: CircleAvatar(
                              backgroundColor: ColourSwatches.forName(colour),
                            ),
                            label: Text(colour),
                            selected: _colours.contains(colour),
                            onSelected: (on) => setState(
                              () => on
                                  ? _colours.add(colour)
                                  : _colours.remove(colour),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (options.vendors.length > 1) ...[
                    const _GroupTitle('Weaver'),
                    _ChipGroup(
                      children: [
                        for (final vendor in options.vendors)
                          FilterChip(
                            label: Text(vendor.name),
                            selected: _vendorIds.contains(vendor.id),
                            onSelected: (on) => setState(
                              () => on
                                  ? _vendorIds.add(vendor.id)
                                  : _vendorIds.remove(vendor.id),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: AppButton.primary(
                label: 'Show results',
                onPressed: () => Navigator.of(context).pop(_build()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTypography.titleMedium)),
          if (trailing != null)
            Text(trailing!, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: children,
  );
}
