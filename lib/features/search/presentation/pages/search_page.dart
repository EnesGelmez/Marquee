import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/usecases/media/add_to_collection.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';
import '../widgets/search_result_tile.dart';

class SearchPage extends StatelessWidget {
  final String? collectionId;

  const SearchPage({super.key, this.collectionId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(search: sl()),
      child: _SearchView(collectionId: collectionId),
    );
  }
}

class _SearchView extends StatefulWidget {
  final String? collectionId;
  const _SearchView({this.collectionId});
  @override State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _addTo      = sl<AddToCollection>();
  final _addedIds   = <int>{};  // tracks tmdbIds added this session

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      context.read<SearchBloc>().add(const SearchLoadNextPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: _SearchBar(
        controller: _controller,
        onChanged:  (q) => context.read<SearchBloc>().add(SearchQueryChanged(q)),
        onClear:    ()  => context.read<SearchBloc>().add(const SearchCleared()),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (ctx, state) {
          if (state.status == SearchStatus.idle) {
            return _IdleState();
          }
          if (state.status == SearchStatus.loading) {
            return ListView.builder(
              itemCount: 8,
              itemBuilder: (_, __) => const SkeletonListTile(),
            );
          }
          if (state.results.isEmpty &&
              state.status == SearchStatus.success) {
            return _EmptyResults(query: state.query);
          }
          return ListView.separated(
            controller:  _scrollCtrl,
            itemCount:   state.results.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color:  context.borderColor.withValues(alpha: 0.5),
              indent: AppSpacing.pagePadding + 52 + AppSpacing.lg,
            ),
            itemBuilder: (_, i) {
              if (i >= state.results.length) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                );
              }
              final item   = state.results[i];
              final collId = widget.collectionId;
              final added  = _addedIds.contains(item.tmdbId);
              return SearchResultTile(
                item:    item,
                added:   added && collId != null,
                onTap:   () => context.push('/media/${item.tmdbId}', extra: item),
                onAdd: collId != null && !added
                    ? () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await _addTo(mediaItem: item, collectionId: collId);
                          setState(() => _addedIds.add(item.tmdbId));
                          HapticFeedback.mediumImpact();
                          messenger.showSnackBar(SnackBar(
                            content: Row(children: [
                              const Icon(Icons.check_circle_rounded,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 8),
                              Text('${item.title} added'),
                            ]),
                            backgroundColor: const Color(0xFF6AB187),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ));
                        } catch (_) {
                          messenger.showSnackBar(const SnackBar(
                            content: Text('Could not add. Try again.'),
                            backgroundColor: Color(0xFFE47070),
                            duration: Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ));
                        }
                      }
                    : null,
              ).animate(delay: (i * 30).ms).fadeIn(duration: 200.ms);
            },
          );
        },
      ),
    );
  }
}

class _SearchBar extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController controller;
  final ValueChanged<String>  onChanged;
  final VoidCallback          onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return Container(
      color:     context.bgColor,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding, AppSpacing.sm,
        AppSpacing.pagePadding, AppSpacing.sm,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller:  controller,
                autofocus:   true,
                onChanged:   onChanged,
                decoration: InputDecoration(
                  hintText:    context.l.searchHint,
                  prefixIcon:  Icon(Icons.search_rounded,
                      color: context.textTertiary, size: 20),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (_, v, __) => v.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              controller.clear();
                              onClear();
                            },
                            child: Icon(Icons.close_rounded,
                                color: context.textTertiary, size: 18),
                          )
                        : const SizedBox.shrink(),
                  ),
                  filled: true,
                ),
                style: AppTypography.bodyMedium(color: context.textPrimary),
                textInputAction: TextInputAction.search,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            TextButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                context.pop();
              },
              child: Text('Cancel',
                  style: AppTypography.labelMedium(color: context.accentColor)),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdleState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🔍', style: const TextStyle(fontSize: 48)),
          const SizedBox(height: AppSpacing.x2l),
          Text(context.l.searchEmptyTitle,
              style: AppTypography.headlineSmall(color: context.textPrimary)),
          const SizedBox(height: AppSpacing.sm),
          Text(context.l.searchEmptyBody,
              style: AppTypography.bodyMedium(color: context.textSecondary),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final String query;
  const _EmptyResults({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('😶‍🌫️', style: const TextStyle(fontSize: 48)),
            const SizedBox(height: AppSpacing.x2l),
            Text(context.l.noResults(query),
                style: AppTypography.headlineSmall(color: context.textPrimary),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text('Try different keywords or check the spelling.',
                style: AppTypography.bodyMedium(color: context.textSecondary),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
