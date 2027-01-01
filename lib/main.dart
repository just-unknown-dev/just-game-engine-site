import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_game_engine_site/app/core/seo/head_sync.dart';
import 'package:just_game_engine_site/app/core/services/analytics.dart';
import 'package:just_game_engine_site/app/core/services/remote_config_service.dart';
import 'package:just_game_engine_site/app/core/theme/app_theme.dart';
import 'package:just_game_engine_site/app/core/theme/theme_cubit.dart';
import 'package:just_game_engine_site/app/routes/app_router.dart';

import 'firebase_options.dart';

final _appRouter = AppRouter();

/// The longest the app waits for the fonts.
const _fontWait = Duration(seconds: 3);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final fonts = _loadFonts().timeout(_fontWait, onTimeout: () {});

  // Firebase starts in the background: nothing on screen waits for it.
  final firebase = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Analytics.startWith(firebase);
  unawaited(
    firebase.then(
      (_) => RemoteConfigService.instance.initialize(),
      onError: (Object e) => debugPrint('Firebase failed to start: $e'),
    ),
  );

  _appRouter.navigationHistory.addListener(
    () => syncHead(_appRouter.urlState.path),
  );

  // Each page's HTML shows its content until Flutter draws its first frame
  // (web/index.html), so build nothing until the fonts are in, rather than
  // swap from fallback text in front of the visitor. Holding only the frame
  // (deferFirstFrame) is not enough: text measured before its font arrives
  // keeps that height (RenderParagraph's intrinsics), and cards cut off
  // their last line.
  await fonts;
  runApp(BlocProvider(create: (_) => ThemeCubit(), child: const MyApp()));
}

/// Every family and weight the site uses. They are bundled
/// (`assets/fonts/`, the files google_fonts would download), so they come
/// from this site and never from fonts.gstatic.com.
Future<void> _loadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    await GoogleFonts.pendingFonts([
      GoogleFonts.majorMonoDisplay(),
      GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w500),
      GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
      GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
      GoogleFonts.inter(),
      GoogleFonts.inter(fontWeight: FontWeight.w500),
      GoogleFonts.inter(fontWeight: FontWeight.w600),
      GoogleFonts.inter(fontWeight: FontWeight.w700),
      GoogleFonts.firaCode(),
    ]);
  } catch (e) {
    // A font that fails to load falls back to the system font.
    debugPrint('Font load failed: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    return MaterialApp.router(
      // The page's own title: MaterialApp writes it to the tab on every
      // build (a theme change too), and syncHead on every navigation.
      onGenerateTitle: (_) => headFor(_appRouter.urlState.path).title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      themeAnimationDuration: const Duration(milliseconds: 220),
      routerConfig: _appRouter.config(),
    );
  }
}
