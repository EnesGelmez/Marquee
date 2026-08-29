import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../bloc/collection_bloc.dart';
import '../bloc/collection_event.dart';
import '../bloc/collection_state.dart';
import '../widgets/media_grid_item.dart';
import '../widgets/media_list_item.dart';

class CollectionDetailPage extends StatelessWidget {
  final String collectionId;

  const CollectionDetailPage({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CollectionBloc(
        getItems: sl(),
        remove:   sl(),
        update:   sl(),
      )..add(CollectionStarted(collectionId)),
      child: _CollectionDetailView(collectionId: collectionId),
    );
  }
}

class _CollectionDetailView extends StatelessWidget {
  final String collectionId;
  const _CollectionDetailView({required this.collectionId});

  void _openSearch(BuildContext context) {
    HapticFeedback.mediumImpact();
    context.push(AppRoutes.search, extra: {'collectionId': collectionId});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openSearch(context),
        backgroundColor: context.accentColor,
        foregroundColor: Colors.white,
        elevation: 0,
        child: const Icon(Icons.add_rounded),
      ),
      body: BlocBuilder<CollectionBloc, CollectionState>(
        builder: (ctx, state) {
          return CustomScrollView(
            slivers: [
              _CollectionSliverAppBar(state: state),
              if (state.status == CollectionStatus.loading)
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:    3,
                      crossAxisSpacing:  AppSpacing.sm,
                      mainAxisSpacing:   AppSpacing.sm,
                      childAspectRatio:  2 / 3.6,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const SkeletonBlock(width: double.infinity, height: double.infinity),
                      childCount: 9,
                    ),
                  ),
                )
              else if (state.items.isEmpty &&
                  state.status == CollectionStatus.success)
                SliverFillRemaining(
                  child: _EmptyCollection(onAddTapped: () => _openSearch(context)),
                )
              else
                _CollectionContent(state: state),
            ],
          );
        },
      ),
    );
  }
}

class _CollectionSliverAppBar extends StatelessWidget {
  final CollectionState state;
  const _CollectionSliverAppBar({required this.state});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned:          true,
      backgroundColor: context.bgColor,
      leading: GestureDetector(
        onTap: () { HapticFeedback.selectionClick(); context.pop(); },
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color:        context.surfaceVarColor,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(Icons.arrow_back_rounded,
              color: context.textPrimary, size: 20),
        ),
      ),
      actions: [
        // View toggle
        GestureDetector(
          onTap: () => context.read<CollectionBloc>().add(const CollectionViewToggled()),
          child: Container(
            margin: const EdgeInsets.only(right: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color:        context.surfaceVarColor,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              state.view == CollectionView.grid
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
              color: context.textSecondary,
              size:  20,
            ),
          ),
        ),

        // Sort
        GestureDetector(
          onTap: () => _showSortSheet(context, state.sort),
          child: Container(
            margin: const EdgeInsets.only(right: AppSpacing.pagePadding),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color:        context.surfaceVarColor,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(Icons.sort_rounded,
                color: context.textSecondary, size: 20),
          ),
        ),
      ],
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${state.items.length} ${state.items.length == 1 ? 'title' : 'titles'}',
            style: AppTypography.labelSmall(color: context.textTertiary),
          ),
        ],
      ),
    );
  }

  void _showSortSheet(BuildContext context, CollectionSort currentSort) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _SortSheet(
        current:  currentSort,
        onSelect: (sort) {
          context.read<CollectionBloc>().add(CollectionSortChanged(sort));
        },
      ),
    );
  }
}

class _CollectionContent extends StatelessWidget {
  final CollectionState state;
  const _CollectionContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final sorted = state.sortedItems;

    if (state.view == CollectionView.grid) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.lg,
          AppSpacing.pagePadding, 40,
        ),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:   3,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing:  AppSpacing.sm,
            childAspectRatio: 2 / 3.6,
          ),
          delegate: SliverChildBuilderDelegate(
            (_, i) => MediaGridItem(
              key:        ValueKey(sorted[i].id),
              item:       sorted[i],
              animIndex:  i,
              onTap: () => context.push(
                '/media/${sorted[i].mediaItem.tmdbId}',
                extra: sorted[i].mediaItem,
              ),
              onRemove: () => context.read<CollectionBloc>().add(
                CollectionItemRemoved(sorted[i].id),
              ),
              onRate: (score) => context.read<CollectionBloc>().add(
                CollectionItemRated(sorted[i], score),
              ),
            ),
            childCount: sorted.length,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 40),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) {
            if (i.isOdd) {
              return Divider(
                height:  1,
                color:   context.borderColor.withValues(alpha: 0.5),
                indent:  AppSpacing.pagePadding + 52 + AppSpacing.lg,
              );
            }
            final item = sorted[i ~/ 2];
            return MediaListItem(
              key:      ValueKey(item.id),
              item:     item,
              onTap: () => context.push(
                '/media/${item.mediaItem.tmdbId}',
                extra: item.mediaItem,
              ),
              onRemove: () => context.read<CollectionBloc>().add(
                CollectionItemRemoved(item.id),
              ),
              onRate: (score) => context.read<CollectionBloc>().add(
                CollectionItemRated(item, score),
              ),
            );
          },
          childCount: sorted.length * 2 - 1,
        ),
      ),
    );
  }
}

class _EmptyCollection extends StatelessWidget {
  final VoidCallback onAddTapped;
  const _EmptyCollection({required this.onAddTapped});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('📭', style: const TextStyle(fontSize: 48)),
            const SizedBox(height: AppSpacing.x2l),
            Text(context.l.collectionEmptyTitle,
                style: AppTypography.headlineSmall(color: context.textPrimary)),
            const SizedBox(height: AppSpacing.sm),
            Text(context.l.collectionEmptyBody,
                style: AppTypography.bodyMedium(color: context.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.x3l),
            TextButton.icon(
              onPressed: onAddTapped,
              icon:  const Icon(Icons.search_rounded),
              label: Text(context.l.search),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortSheet extends StatelessWidget {
  final CollectionSort    current;
  final ValueChanged<CollectionSort> onSelect;

  const _SortSheet({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final options = [
      (CollectionSort.recentlyAdded,  context.l.sortRecentlyAdded, Icons.access_time_rounded),
      (CollectionSort.releaseDate,    context.l.sortReleaseDate,   Icons.calendar_today_rounded),
      (CollectionSort.rating,         context.l.sortRating,        Icons.star_outline_rounded),
      (CollectionSort.personalRating, 'My Rating',                 Icons.star_rounded),
      (CollectionSort.alphabetical,   context.l.sortAlphabetical,  Icons.sort_by_alpha_rounded),
    ];

    return Container(
      decoration: BoxDecoration(
        color:        context.surfaceColor,
        borderRadius: AppRadius.sheetRadius,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color:        context.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(context.l.sortBy,
                  style: AppTypography.headlineSmall(color: context.textPrimary)),
            ),
            const Divider(),
            ...options.map((o) => ListTile(
                  leading: Icon(o.$3, color: context.textSecondary, size: 20),
                  title:   Text(o.$2,
                      style: AppTypography.bodyMedium(color: context.textPrimary)),
                  trailing: o.$1 == current
                      ? Icon(Icons.check_rounded,
                          color: context.accentColor, size: 20)
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    onSelect(o.$1);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
