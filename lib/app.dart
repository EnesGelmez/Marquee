import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/bloc/settings_event.dart';
import 'features/settings/presentation/bloc/settings_state.dart';
import 'l10n/app_localizations.dart';

// Root widget. SettingsBloc at the top controls theme & locale globally.
class MarqueeApp extends StatefulWidget {
  const MarqueeApp({super.key});

  @override
  State<MarqueeApp> createState() => _MarqueeAppState();
}

class _MarqueeAppState extends State<MarqueeApp> {
  final _router = AppRouter.createRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsBloc()..add(const SettingsStarted()),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (ctx, settings) {
          return MaterialApp.router(
            title:             'Marquee',
            debugShowCheckedModeBanner: false,

            // Theme
            theme:             AppTheme.light(),
            darkTheme:         AppTheme.dark(),
            themeMode:         settings.themeMode,

            // Localization
            locale:            Locale(settings.languageCode),
            supportedLocales: const [
              Locale('en'),
              Locale('tr'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            // Navigation
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
