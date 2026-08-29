import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/extensions.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';


class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const _SettingsView();
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title:   Text(context.l.settings, style: AppTypography.headlineMedium(color: context.textPrimary)),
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
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (ctx, state) => ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
            vertical:   AppSpacing.lg,
          ),
          children: [
            // ── Appearance ───────────────────────────────────────────────
            _SectionHeader(context.l.appearance),
            _SettingsCard(children: [
              _ThemeTile(current: state.themeMode),
              const _Divider(),
              _LanguageTile(current: state.languageCode),
            ]),
            const SizedBox(height: AppSpacing.x3l),

            // ── About ─────────────────────────────────────────────────────
            _SectionHeader(context.l.about),
            _SettingsCard(children: [
              _InfoTile(
                icon:  Icons.info_outline_rounded,
                label: context.l.version('1.0.0'),
                value: '',
              ),
              const _Divider(),
              _TapTile(
                icon:  Icons.movie_filter_outlined,
                label: 'TMDB Attribution',
                onTap: () => _showAttribution(context),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _showAttribution(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title:   const Text('TMDB'),
        content: const Text(
          'This product uses the TMDB API but is not endorsed or certified by TMDB.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        child: Text(title.toUpperCase(),
            style: AppTypography.overline(color: context.textTertiary)),
      );
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        context.surfaceColor,
        borderRadius: AppRadius.cardRadius,
        border:       Border.all(color: context.borderColor),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        color:  context.borderColor,
        indent: AppSpacing.pagePadding,
      );
}

class _ThemeTile extends StatelessWidget {
  final ThemeMode current;
  const _ThemeTile({required this.current});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contrast_rounded, color: context.textSecondary, size: 20),
              const SizedBox(width: AppSpacing.md),
              Text(context.l.theme,
                  style: AppTypography.bodyMedium(color: context.textPrimary)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              ThemeMode.system,
              ThemeMode.light,
              ThemeMode.dark,
            ].map((mode) {
              final labels = {
                ThemeMode.system: context.l.themeSystem,
                ThemeMode.light:  context.l.themeLight,
                ThemeMode.dark:   context.l.themeDark,
              };
              final isSelected = mode == current;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context.read<SettingsBloc>().add(SettingsThemeChanged(mode));
                  },
                  child: AnimatedContainer(
                    duration:  const Duration(milliseconds: 200),
                    margin:    const EdgeInsets.only(right: AppSpacing.xs),
                    padding:   const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color:        isSelected
                          ? context.accentColor
                          : context.surfaceVarColor,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Center(
                      child: Text(
                        labels[mode]!,
                        style: AppTypography.labelMedium(
                          color: isSelected ? Colors.white : context.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String current;
  const _LanguageTile({required this.current});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      leading:  Icon(Icons.language_rounded, color: context.textSecondary, size: 20),
      title:    Text(context.l.language,
          style: AppTypography.bodyMedium(color: context.textPrimary)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            current == 'tr' ? context.l.langTurkish : context.l.langEnglish,
            style: AppTypography.bodyMedium(color: context.textSecondary),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.chevron_right_rounded, color: context.textTertiary),
        ],
      ),
      onTap: () => _showLanguagePicker(context, current),
    );
  }

  void _showLanguagePicker(BuildContext context, String current) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: context.read<SettingsBloc>(),
        child: _LanguageSheet(current: current),
      ),
    );
  }
}

class _LanguageSheet extends StatelessWidget {
  final String current;
  const _LanguageSheet({required this.current});

  @override
  Widget build(BuildContext context) {
    final langs = [('en', context.l.langEnglish, '🇬🇧'), ('tr', context.l.langTurkish, '🇹🇷')];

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
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding, vertical: AppSpacing.sm),
              child: Text(context.l.language,
                  style: AppTypography.headlineSmall(color: context.textPrimary)),
            ),
            const Divider(),
            ...langs.map((l) => ListTile(
                  leading: Text(l.$3, style: const TextStyle(fontSize: 22)),
                  title:   Text(l.$2,
                      style: AppTypography.bodyMedium(color: context.textPrimary)),
                  trailing: l.$1 == current
                      ? Icon(Icons.check_rounded, color: context.accentColor)
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context.read<SettingsBloc>().add(
                        SettingsLanguageChanged(l.$1));
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;

  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        leading:  Icon(icon, color: context.textSecondary, size: 20),
        title:    Text(label,
            style: AppTypography.bodyMedium(color: context.textPrimary)),
        trailing: Text(value,
            style: AppTypography.bodyMedium(color: context.textSecondary)),
      );
}

class _TapTile extends StatelessWidget {
  final IconData  icon;
  final String    label;
  final VoidCallback onTap;

  const _TapTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        leading:  Icon(icon, color: context.textSecondary, size: 20),
        title:    Text(label,
            style: AppTypography.bodyMedium(color: context.textPrimary)),
        trailing: Icon(Icons.chevron_right_rounded,
            color: context.textTertiary, size: 20),
        onTap:    onTap,
      );
}
