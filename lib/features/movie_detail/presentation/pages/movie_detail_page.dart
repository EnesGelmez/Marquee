import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/entities/media_item.dart';
import '../../../../shared/widgets/bottom_sheet_handle.dart';
import '../../../../shared/widgets/media_poster.dart';
import '../bloc/movie_detail_bloc.dart';
import '../bloc/movie_detail_event.dart';
import '../bloc/movie_detail_state.dart';

class MovieDetailPage extends StatelessWidget {
  final MediaItem mediaItem;

  const MovieDetailPage({super.key, required this.mediaItem});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MovieDetailBloc(
        getDetails:          sl(),
        getCollections:      sl(),
        addTo:               sl(),
        removeFromByMedia:   sl(),
        getCollectionsForMedia: sl(),
      )..add(MovieDetailStarted(mediaItem)),
      child: const _MovieDetailView(),
    );
  }
}

class _MovieDetailView extends StatelessWidget {
  const _MovieDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieDetailBloc, MovieDetailState>(
      builder: (ctx, state) {
        final item = state.mediaItem;
        if (item == null) return const Scaffold();

        return Scaffold(
          backgroundColor: context.bgColor,
          body: CustomScrollView(
            slivers: [
              _HeroSliver(item: item),
              _ContentSliver(state: state),
            ],
          ),
          bottomNavigationBar: _AddToCollectionBar(state: state),
        );
      },
    );
  }
}

// ── Cinematic hero header ─────────────────────────────────────────────────────

class _HeroSliver extends StatelessWidget {
  final MediaItem item;
  const _HeroSliver({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark    = context.isDark;
    final backdropUrl = AppConfig.backdropUrl(item.backdropPath, original: false);

    return SliverAppBar(
      expandedHeight: 320,
      pinned:          true,
      stretch:         true,
      backgroundColor: context.bgColor,
      leading: GestureDetector(
        onTap: () { HapticFeedback.selectionClick(); context.pop(); },
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color:        Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: const Icon(Icons.arrow_back_rounded,
              color: Colors.white, size: 20),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Backdrop
            if (backdropUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: backdropUrl,
                fit:      BoxFit.cover,
                placeholder: (_, __) => Container(color: context.surfaceVarColor),
              )
            else
              Container(color: context.surfaceVarColor),

            // Gradient overlay — fades into bg color
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.backdropGradient(isDark),
              ),
            ),

            // Poster + metadata overlay at the bottom
            Positioned(
              left:   AppSpacing.pagePadding,
              right:  AppSpacing.pagePadding,
              bottom: AppSpacing.x2l,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Poster
                  Hero(
                    tag: 'poster_${item.tmdbId}',
                    child: MediaPoster(
                      posterPath:   item.posterPath,
                      width:        90,
                      height:       135,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),

                  const SizedBox(width: AppSpacing.lg),

                  // Title + metadata
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize:       MainAxisSize.min,
                      children: [
                        // Type chip
                        _TypeChip(
                          label: item.isMovie ? context.l.movie : context.l.tvShow,
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Title
                        Text(
                          item.title,
                          style: AppTypography.headlineMedium(color: Colors.white),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: AppSpacing.xs),

                        // Year + Runtime/Seasons
                        Row(
                          children: [
                            if (item.displayYear.isNotEmpty)
                              Text(item.displayYear,
                                  style: AppTypography.labelMedium(
                                      color: Colors.white70)),
                            if (item.isMovie && item.runtime != null) ...[
                              Text(' · ', style: AppTypography.labelMedium(
                                  color: Colors.white70)),
                              Text(item.runtimeFormatted,
                                  style: AppTypography.labelMedium(
                                      color: Colors.white70)),
                            ],
                            if (item.isTV && item.numberOfSeasons != null) ...[
                              Text(' · ', style: AppTypography.labelMedium(
                                  color: Colors.white70)),
                              Text(
                                context.l.seasons(item.numberOfSeasons!),
                                style: AppTypography.labelMedium(color: Colors.white70),
                              ),
                            ],
                          ],
                        ),

                        // Rating
                        if (item.voteAverage > 0) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 14, color: Color(0xFFD4A027)),
                              const SizedBox(width: 4),
                              Text(
                                '${item.voteAverage.toRatingString()} (${_formatCount(item.voteCount)})',
                                style: AppTypography.labelMedium(color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

// ── Content sliver ────────────────────────────────────────────────────────────

class _ContentSliver extends StatelessWidget {
  final MovieDetailState state;
  const _ContentSliver({required this.state});

  @override
  Widget build(BuildContext context) {
    final item = state.mediaItem!;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding, AppSpacing.x2l,
        AppSpacing.pagePadding, 120,
      ),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          // Tagline
          if (item.tagline != null && item.tagline!.isNotEmpty) ...[
            Text(
              '"${item.tagline}"',
              style: AppTypography.displaySmall(color: context.accentColor)
                  .copyWith(fontStyle: FontStyle.italic),
            ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
            const SizedBox(height: AppSpacing.x2l),
          ],

          // Genres
          if (item.genres.isNotEmpty) ...[
            _GenreChips(genres: item.genres),
            const SizedBox(height: AppSpacing.x2l),
          ],

          // Director / Creator
          if (item.director != null) ...[
            _MetaRow(
              icon:  Icons.movie_creation_outlined,
              label: item.isMovie ? context.l.director : context.l.creator,
              value: item.director!,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Overview
          if (item.overview != null && item.overview!.isNotEmpty) ...[
            Text(context.l.overview,
                style: AppTypography.titleLarge(color: context.textPrimary)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.overview!,
              style: AppTypography.bodyLarge(color: context.textSecondary),
            ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
            const SizedBox(height: AppSpacing.x3l),
          ],

          // Cast
          if (item.cast.isNotEmpty) ...[
            Text(context.l.cast,
                style: AppTypography.titleLarge(color: context.textPrimary)),
            const SizedBox(height: AppSpacing.lg),
            _CastRow(cast: item.cast),
            const SizedBox(height: AppSpacing.x3l),
          ],

          // Details grid
          _DetailsGrid(item: item),
        ]),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  const _TypeChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border:       Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text(label,
          style: AppTypography.labelSmall(color: Colors.white)),
    );
  }
}

class _GenreChips extends StatelessWidget {
  final List<String> genres;
  const _GenreChips({required this.genres});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing:    AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: genres.map((g) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color:        context.surfaceVarColor,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border:       Border.all(color: context.borderColor),
        ),
        child: Text(g, style: AppTypography.labelMedium(color: context.textSecondary)),
      )).toList(),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;

  const _MetaRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: context.textTertiary),
        const SizedBox(width: AppSpacing.sm),
        Text('$label: ', style: AppTypography.labelMedium(color: context.textTertiary)),
        Expanded(
          child: Text(value,
              style: AppTypography.labelMedium(color: context.textPrimary),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _CastRow extends StatelessWidget {
  final List<CastMember> cast;
  const _CastRow({required this.cast});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection:  Axis.horizontal,
        itemCount:        cast.take(15).length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, i) {
          final member = cast[i];
          final profileUrl = AppConfig.profileUrl(member.profilePath);

          return SizedBox(
            width: 68,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: context.surfaceVarColor,
                  backgroundImage: profileUrl.isNotEmpty
                      ? CachedNetworkImageProvider(profileUrl)
                      : null,
                  child: profileUrl.isEmpty
                      ? Icon(Icons.person_outline, color: context.textTertiary)
                      : null,
                ),
                const SizedBox(height: 6),
                Text(
                  member.name,
                  style:    AppTypography.labelSmall(color: context.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailsGrid extends StatelessWidget {
  final MediaItem item;
  const _DetailsGrid({required this.item});

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[];

    if (item.originalLanguage != null && item.originalLanguage!.isNotEmpty) {
      rows.add(('Language', item.originalLanguage!.toUpperCase()));
    }
    if (item.productionCountries.isNotEmpty) {
      rows.add(('Country', item.productionCountries.take(2).join(', ')));
    }
    if (item.status != null && item.status!.isNotEmpty) {
      rows.add(('Status', item.status!));
    }
    if (item.isTV && item.numberOfEpisodes != null) {
      rows.add(('Episodes', '${item.numberOfEpisodes}'));
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Details',
            style: AppTypography.titleLarge(color: context.textPrimary)),
        const SizedBox(height: AppSpacing.lg),
        Container(
          decoration: BoxDecoration(
            color:        context.surfaceVarColor,
            borderRadius: AppRadius.cardRadius,
          ),
          child: Column(
            children: rows.asMap().entries.map((e) {
              final isLast = e.key == rows.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical:   AppSpacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.value.$1,
                            style: AppTypography.bodyMedium(
                                color: context.textSecondary)),
                        Text(e.value.$2,
                            style: AppTypography.bodyMedium(
                                color: context.textPrimary)),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(height: 1, color: context.borderColor),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ── Add to Collection bottom bar ──────────────────────────────────────────────

class _AddToCollectionBar extends StatelessWidget {
  final MovieDetailState state;
  const _AddToCollectionBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final item = state.mediaItem;
    if (item == null) return const SizedBox.shrink();

    final inAnyCollection = state.collectionIds.isNotEmpty;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.lg,
        AppSpacing.pagePadding,
        context.padding.bottom + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: context.bgColor,
        border: Border(
          top: BorderSide(color: context.borderColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          if (inAnyCollection)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Icon(Icons.check_circle_rounded,
                  color: const Color(0xFF6AB187), size: 22),
            ),
          Expanded(
            child: FilledButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                _showCollectionPicker(context);
              },
              icon:  const Icon(Icons.add_rounded, size: 18),
              label: Text(
                context.l.addToCollection,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCollectionPicker(BuildContext context) {
    showModalBottomSheet(
      context:      context,
      isScrollControlled: true,
      builder: (ctx) => BlocProvider.value(
        value: context.read<MovieDetailBloc>(),
        child: const _CollectionPickerSheet(),
      ),
    );
  }
}

class _CollectionPickerSheet extends StatelessWidget {
  const _CollectionPickerSheet();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieDetailBloc, MovieDetailState>(
      builder: (context, state) {
        return Container(
          constraints: BoxConstraints(maxHeight: context.screenHeight * 0.7),
          decoration: BoxDecoration(
            color:        context.surfaceColor,
            borderRadius: AppRadius.sheetRadius,
          ),
          child: Column(
            children: [
              const BottomSheetHandle(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                  vertical:   AppSpacing.sm,
                ),
                child: Text(context.l.addToCollection,
                    style: AppTypography.headlineSmall(color: context.textPrimary)),
              ),
              const Divider(),
              Expanded(
                child: state.allCollections.isEmpty
                    ? Center(
                        child: Text('No collections yet.',
                            style: AppTypography.bodyMedium(
                                color: context.textSecondary)),
                      )
                    : ListView.builder(
                        itemCount: state.allCollections.length,
                        itemBuilder: (_, i) {
                          final collection = state.allCollections[i];
                          final inCollection = state.isInCollection(collection.id);
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: ListTile(
                              key: ValueKey('${collection.id}_$inCollection'),
                              leading: CircleAvatar(
                                backgroundColor: collection.color.withValues(alpha: 0.2),
                                child: Text(collection.icon,
                                    style: const TextStyle(fontSize: 18)),
                              ),
                              title: Text(collection.name,
                                  style: AppTypography.bodyMedium(
                                      color: context.textPrimary)),
                              subtitle: Text(
                                '${collection.itemCount} titles',
                                style: AppTypography.labelSmall(
                                    color: context.textTertiary),
                              ),
                              trailing: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: inCollection
                                    ? Icon(Icons.check_circle_rounded,
                                        key: const ValueKey('check'),
                                        color: const Color(0xFF6AB187))
                                    : Icon(Icons.add_circle_outline_rounded,
                                        key: const ValueKey('add'),
                                        color: context.textTertiary),
                              ),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                if (inCollection) {
                                  context.read<MovieDetailBloc>().add(
                                    MovieDetailRemoveFromCollection(collection.id),
                                  );
                                } else {
                                  context.read<MovieDetailBloc>().add(
                                    MovieDetailAddToCollection(collection.id),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      },
    );
  }
}

