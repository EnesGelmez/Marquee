import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../domain/entities/collection.dart';
import '../../../../domain/entities/media_item.dart';
import '../../../../shared/widgets/media_poster.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/collection_card.dart';
import '../widgets/home_empty_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(
        getAll:       sl(),
        create:       sl(),
        update:       sl(),
        delete:       sl(),
        getTrending:  sl(),
      )..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: CustomScrollView(
        slivers: [
          _HomeAppBar(),
          _HomeBody(),
        ],
      ),
      floatingActionButton: _CreateFab(),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned:        false,
      floating:      true,
      snap:          true,
      backgroundColor: context.bgColor,
      expandedHeight: 80,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, 0, AppSpacing.pagePadding, AppSpacing.lg,
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _MarqueeLogo(),
            Row(
              children: [
                _IconBtn(
                  icon: Icons.search_rounded,
                  onTap: () => context.push(AppRoutes.search),
                ),
                const SizedBox(width: AppSpacing.xs),
                _IconBtn(
                  icon: Icons.settings_outlined,
                  onTap: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color:        context.surfaceVarColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Icon(icon, size: 18, color: context.textSecondary),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (ctx, state) {
        if (state.status == HomeStatus.loading) {
          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding, AppSpacing.lg,
              AppSpacing.pagePadding, 0,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, __) => const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: SkeletonCollectionCard(),
                ),
                childCount: 4,
              ),
            ),
          );
        }

        if (state.collections.isEmpty) {
          return SliverFillRemaining(
            child: HomeEmptyState(
              onCreateTapped: () => _showCreateSheet(context),
            ),
          );
        }

        return SliverMainAxisGroup(
          slivers: [
            // ── Trending section ───────────────────────────────────────────
            if (state.trending.isNotEmpty)
              SliverToBoxAdapter(
                child: _TrendingSection(items: state.trending),
              ),

            // ── Collections list ───────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding, AppSpacing.lg,
                AppSpacing.pagePadding, 120,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final collection = state.collections[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: CollectionCard(
                        collection: collection,
                        animIndex:  i,
                        onTap: () => context.push('/collection/${collection.id}'),
                        onEdit:   () => _showEditSheet(context, collection),
                        onDelete: () => _confirmDelete(context, collection),
                      ),
                    );
                  },
                  childCount: state.collections.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context:      context,
      isScrollControlled: true,
      builder: (ctx) => BlocProvider.value(
        value: context.read<HomeBloc>(),
        child: const _CollectionFormSheet(),
      ),
    );
  }

  void _showEditSheet(BuildContext context, Collection collection) {
    showModalBottomSheet(
      context:      context,
      isScrollControlled: true,
      builder: (ctx) => BlocProvider.value(
        value: context.read<HomeBloc>(),
        child: _CollectionFormSheet(existing: collection),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Collection collection) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${collection.name}"?',
            style: AppTypography.titleLarge(color: context.textPrimary)),
        content: Text(
          "This won't remove the titles from your library.",
          style: AppTypography.bodyMedium(color: context.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<HomeBloc>().add(HomeDeleteCollection(collection.id));
            },
            child: Text(context.l.delete, style: const TextStyle(color: Color(0xFFE47070))),
          ),
        ],
      ),
    );
  }
}

class _CreateFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        HapticFeedback.mediumImpact();
        showModalBottomSheet(
          context:     context,
          isScrollControlled: true,
          builder: (ctx) => BlocProvider.value(
            value: context.read<HomeBloc>(),
            child: const _CollectionFormSheet(),
          ),
        );
      },
      backgroundColor: context.accentColor,
      foregroundColor: Colors.white,
      elevation:       0,
      icon:  const Icon(Icons.add_rounded),
      label: Text(context.l.newCollection, style: AppTypography.labelLarge(color: Colors.white)),
    );
  }
}

// ── Create / Edit Sheet ────────────────────────────────────────────────────────

class _CollectionFormSheet extends StatefulWidget {
  final Collection? existing;
  const _CollectionFormSheet({this.existing});

  @override
  State<_CollectionFormSheet> createState() => _CollectionFormSheetState();
}

class _CollectionFormSheetState extends State<_CollectionFormSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late Color    _selectedColor;
  late String   _selectedIcon;

  static const _icons = ['🎬', '⭐', '❤️', '🌙', '🔮', '🎭', '🌟', '💫', '🎞️', '📽️', '🎥', '✨'];

  @override
  void initState() {
    super.initState();
    _nameCtrl      = TextEditingController(text: widget.existing?.name ?? '');
    _descCtrl      = TextEditingController(text: widget.existing?.description ?? '');
    _selectedColor = widget.existing?.color ?? AppColors.collectionPalette.first;
    _selectedIcon  = widget.existing?.icon  ?? '🎬';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final now = DateTime.now();
    if (widget.existing != null) {
      context.read<HomeBloc>().add(
        HomeUpdateCollection(widget.existing!.copyWith(
          name:        name,
          description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          color:       _selectedColor,
          icon:        _selectedIcon,
          updatedAt:   now,
        )),
      );
    } else {
      context.read<HomeBloc>().add(
        HomeCreateCollection(Collection(
          id:          sl<Uuid>().v4(),
          name:        name,
          description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
          color:       _selectedColor,
          icon:        _selectedIcon,
          createdAt:   now,
          updatedAt:   now,
        )),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Padding(
      padding: EdgeInsets.only(bottom: context.viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color:        context.surfaceColor,
          borderRadius: AppRadius.sheetRadius,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding, 0,
              AppSpacing.pagePadding, AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 36, height: 4,
                    margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    decoration: BoxDecoration(
                      color:        context.borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Text(
                  widget.existing != null ? context.l.edit : context.l.newCollection,
                  style: AppTypography.headlineMedium(color: context.textPrimary),
                ),
                const SizedBox(height: AppSpacing.x2l),

                // Icon picker
                SizedBox(
                  height: 52,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount:       _icons.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (_, i) {
                      final icon     = _icons[i];
                      final selected = icon == _selectedIcon;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedIcon = icon);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            color:        selected
                                ? _selectedColor.withValues(alpha: 0.2)
                                : context.surfaceVarColor,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border:       selected
                                ? Border.all(color: _selectedColor, width: 1.5)
                                : null,
                          ),
                          child: Center(
                            child: Text(icon, style: const TextStyle(fontSize: 22)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.x2l),

                // Name field
                TextField(
                  controller:  _nameCtrl,
                  autofocus:   widget.existing == null,
                  decoration: InputDecoration(
                    hintText: context.l.collectionName,
                    filled:   true,
                  ),
                  style: AppTypography.bodyLarge(color: context.textPrimary),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.md),

                // Description field
                TextField(
                  controller:  _descCtrl,
                  decoration: InputDecoration(
                    hintText: context.l.collectionDescription,
                    filled:   true,
                  ),
                  style: AppTypography.bodyLarge(color: context.textPrimary),
                ),
                const SizedBox(height: AppSpacing.x2l),

                // Color picker
                Text(
                  'Color',
                  style: AppTypography.labelMedium(color: context.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing:  AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: AppColors.collectionPalette.map((color) {
                    final selected = color.toARGB32() == _selectedColor.toARGB32();
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedColor = color);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color:  color,
                          shape:  BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color:  isDark ? Colors.white : context.textPrimary,
                                  width:  2.5,
                                )
                              : null,
                          boxShadow: selected
                              ? [BoxShadow(color: color.withValues(alpha: 0.4),
                                  blurRadius: 8, offset: const Offset(0, 3))]
                              : [],
                        ),
                        child: selected
                            ? Icon(Icons.check_rounded,
                                color: color.computeLuminance() > 0.4
                                    ? Colors.black87 : Colors.white,
                                size: 18)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.x3l),

                // Submit
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: Text(widget.existing != null ? context.l.save : context.l.create),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Trending Section ───────────────────────────────────────────────────────────

class _TrendingSection extends StatelessWidget {
  final List<MediaItem> items;
  const _TrendingSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding, AppSpacing.lg, AppSpacing.pagePadding, AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Trending', style: AppTypography.titleLarge(color: context.textPrimary)),
              const SizedBox(width: AppSpacing.sm),
              Text('Today', style: AppTypography.labelMedium(color: context.textSecondary)),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, i) {
              final item = items[i];
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.push('/media/${item.tmdbId}', extra: item);
                },
                child: SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: MediaPoster(
                          posterPath:   item.posterPath,
                          width:        120,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          heroTag:      'trending_${item.tmdbId}',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.title,
                        maxLines:  1,
                        overflow:  TextOverflow.ellipsis,
                        style: AppTypography.labelSmall(color: context.textSecondary),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Marquee Brand Logo ─────────────────────────────────────────────────────────

class _MarqueeLogo extends StatelessWidget {
  const _MarqueeLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 34, height: 34,
          child: CustomPaint(
            painter: _FilmBadgePainter(color: context.accentColor),
            child: Center(
              child: Text(
                'M',
                style: AppTypography.displaySmall(color: Colors.white).copyWith(
                  fontSize:   19,
                  fontWeight: FontWeight.w700,
                  height:     1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'arquee',
          style: AppTypography.displaySmall(color: context.textPrimary),
        ),
      ],
    );
  }
}

class _FilmBadgePainter extends CustomPainter {
  final Color color;
  const _FilmBadgePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(7),
      ),
      fill,
    );

    // Film perforation notches on left and right edges
    final notch = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    const nW = 3.5;
    const nH = 5.0;
    final midY = size.height / 2;

    for (final x in [3.0, size.width - nW - 3]) {
      for (final dy in [-8.0, 2.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, midY + dy, nW, nH),
            const Radius.circular(1),
          ),
          notch,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FilmBadgePainter old) => old.color != color;
}
