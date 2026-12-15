import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/search_cubit.dart';

/// Search with suggestions, recent searches and results.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _search(String term) {
    _controller.text = term;
    _focusNode.unfocus();
    context.read<SearchCubit>().submit(term);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Navigator.of(context).canPop() ? 0 : AppSpacing.md,
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (text) {
            setState(() {});
            cubit.textChanged(text);
          },
          onSubmitted: (_) => cubit.submit(_controller.text),
          decoration: InputDecoration(
            hintText: 'Search sarees, weaves, weavers',
            isDense: true,
            prefixIcon: const Icon(Icons.search_rounded),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            border: const OutlineInputBorder(
              borderRadius: AppRadius.pillAll,
              borderSide: BorderSide(color: AppColors.divider),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.pillAll,
              borderSide: BorderSide(color: AppColors.divider),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.pillAll,
              borderSide: BorderSide(color: AppColors.maroon, width: 1.4),
            ),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      setState(() {});
                      cubit.textChanged('');
                      _focusNode.requestFocus();
                    },
                  ),
          ),
        ),
        actions: const [SizedBox(width: AppSpacing.md)],
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) => switch (state.status) {
          SearchStatus.idle => _IdleView(state: state, onSearch: _search),
          SearchStatus.suggesting => _SuggestionList(
            text: state.text,
            suggestions: state.suggestions,
            onSearch: _search,
          ),
          SearchStatus.searching => const Center(child: AppLoadingIndicator()),
          SearchStatus.failure => AppErrorView(
            message: state.errorMessage ?? 'Something unexpected happened.',
            onRetry: () => cubit.submit(state.submittedText),
          ),
          SearchStatus.results when state.results.isEmpty => AppEmptyView(
            icon: Icons.search_off_rounded,
            title: 'No results for "${state.submittedText}"',
            message:
                'Check the spelling, or try a weave such as Pasapalli or '
                'Bomkai.',
          ),
          SearchStatus.results => _Results(state: state),
        },
      ),
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({required this.state, required this.onSearch});

  final SearchState state;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AppSpacing.md,
        gutter,
        AppSpacing.xl,
      ),
      children: [
        if (state.recentSearches.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent searches',
                  style: AppTypography.titleMedium,
                ),
              ),
              AppButton.text(
                label: 'Clear',
                onPressed: context.read<SearchCubit>().clearRecentSearches,
              ),
            ],
          ),
          for (final term in state.recentSearches)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.history_rounded,
                color: AppColors.textMuted,
              ),
              title: Text(term),
              onTap: () => onSearch(term),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text('Popular searches', style: AppTypography.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final term in SearchCubit.popularSearches)
              ActionChip(label: Text(term), onPressed: () => onSearch(term)),
          ],
        ),
      ],
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({
    required this.text,
    required this.suggestions,
    required this.onSearch,
  });

  final String text;
  final List<String> suggestions;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.search_rounded, color: AppColors.maroon),
          title: Text('Search for "${text.trim()}"'),
          onTap: () => onSearch(text.trim()),
        ),
        for (final suggestion in suggestions)
          ListTile(
            leading: const Icon(
              Icons.north_west_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
            title: Text(suggestion),
            onTap: () => onSearch(suggestion),
          ),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final shown = state.results.length;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AppSpacing.md,
              gutter,
              AppSpacing.md,
            ),
            child: Text(
              shown < state.totalCount
                  ? 'Showing $shown of ${state.totalCount} results'
                  : '${state.totalCount} '
                        '${state.totalCount == 1 ? 'result' : 'results'}',
              style: AppTypography.bodyMedium,
            ),
          ),
        ),
        SliverProductGrid(
          gutter: gutter,
          itemCount: shown,
          itemBuilder: (context, index) {
            final product = state.results[index];
            return ProductCard(
              name: product.name,
              vendorName: product.vendorName,
              pricePaise: product.pricePaise,
              mrpPaise: product.mrpPaise,
              imagePlaceholderLabel: product.coverImage.placeholderLabel,
              imageUrl: product.coverImage.url,
              isWishlisted: state.wishlistIds.contains(product.id),
              onWishlistToggle: () => cubit.toggleWishlist(product.id),
              onTap: () =>
                  context.push(AppRoutes.productDetailsPath(product.id)),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}
