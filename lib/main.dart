import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'screens/capsules_settings_screen.dart';
import 'screens/challenges_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/pillars_screen.dart';
import 'screens/widget_studio_screen.dart';
import 'state/momentum_store.dart';
import 'theme/momentum_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    ChangeNotifierProvider(
      create: (_) => MomentumStore()..initialize(),
      child: const MomentumApp(),
    ),
  );
}

class MomentumApp extends StatefulWidget {
  const MomentumApp({super.key});

  @override
  State<MomentumApp> createState() => _MomentumAppState();
}

class _MomentumAppState extends State<MomentumApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<MomentumStore>().pullFromHomeWidgets();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    return MaterialApp(
      title: 'Lueur',
      debugShowCheckedModeBanner: false,
      theme: MomentumTheme.lightTheme(),
      darkTheme: MomentumTheme.darkTheme(),
      themeMode: store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('fr', 'FR'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('en', 'US'),
      ],
      home: const _MomentumShell(),
    );
  }
}

class _MomentumShell extends StatefulWidget {
  const _MomentumShell();

  @override
  State<_MomentumShell> createState() => _MomentumShellState();
}

class _MomentumShellState extends State<_MomentumShell> {
  int _tabIndex = 0;

  static const _screens = <Widget>[
    FeedScreen(),
    PillarsScreen(),
    WidgetStudioScreen(),
    ChallengesScreen(),
    CapsulesSettingsScreen(),
  ];

  static const _navItems = <({IconData icon, IconData activeIcon, String label})>[
    (
      icon: Icons.auto_stories_outlined,
      activeIcon: Icons.auto_stories_rounded,
      label: 'Flux',
    ),
    (
      icon: Icons.wb_sunny_outlined,
      activeIcon: Icons.wb_sunny_rounded,
      label: 'Aujourd’hui',
    ),
    (
      icon: Icons.dashboard_customize_outlined,
      activeIcon: Icons.dashboard_customize_rounded,
      label: 'Widgets',
    ),
    (
      icon: Icons.flag_outlined,
      activeIcon: Icons.flag_rounded,
      label: 'Défis',
    ),
    (
      icon: Icons.mail_outline_rounded,
      activeIcon: Icons.mail_rounded,
      label: 'Moi',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    final tokens = context.lueur;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!store.initialized) {
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: tokens.accent,
            ),
          ),
        ),
      );
    }

    // FeedScreen uses the selected widget palette as its canvas
    final feedPalette = MomentumTheme.paletteById(store.widgetStyle.paletteId);
    final feedIsDark =
        ThemeData.estimateBrightnessForColor(feedPalette.background) ==
            Brightness.dark;
    final effectiveDarkChrome = _tabIndex == 0 ? feedIsDark : isDark;
    final barBg = _tabIndex == 0 ? feedPalette.background : tokens.surface;
    final barBorder = _tabIndex == 0
        ? feedPalette.textPrimary.withValues(alpha: 0.08)
        : tokens.hairline;
    final barActive = _tabIndex == 0 ? feedPalette.accent : tokens.accent;
    final barInactive = _tabIndex == 0
        ? feedPalette.textSecondary.withValues(alpha: 0.72)
        : tokens.inkSubtle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            effectiveDarkChrome ? Brightness.light : Brightness.dark,
        statusBarBrightness:
            effectiveDarkChrome ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: barBg,
        systemNavigationBarIconBrightness:
            effectiveDarkChrome ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: IndexedStack(
          index: _tabIndex,
          children: _screens,
        ),
        bottomNavigationBar: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: barBg,
            border: Border(top: BorderSide(color: barBorder, width: 0.75)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 62,
              child: Row(
                children: List.generate(_navItems.length, (idx) {
                  final item = _navItems[idx];
                  final selected = idx == _tabIndex;
                  return Expanded(
                    child: Semantics(
                      selected: selected,
                      button: true,
                      label: item.label,
                      child: InkWell(
                        onTap: () {
                          if (_tabIndex == idx) return;
                          HapticFeedback.selectionClick();
                          setState(() => _tabIndex = idx);
                        },
                        splashColor: Colors.transparent,
                        highlightColor: barActive.withValues(alpha: 0.06),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: selected ? barActive : barInactive,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: MomentumTheme.fontSans,
                                fontSize: 10.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                letterSpacing: 0.1,
                                color: selected ? barActive : barInactive,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
