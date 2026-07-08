import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/session_state.dart';
import 'core/language_state.dart';
import 'core/theme_controller.dart';
import 'core/service_locator.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'screens/landing_screen.dart';
import 'screens/listings_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/landowner_dashboard_screen.dart';

void main() {
  runApp(const AgrilinkApp());
}

class AgrilinkApp extends StatelessWidget {
  const AgrilinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionState(ServiceLocator.auth)),
        ChangeNotifierProvider(create: (_) => LanguageState()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: const _ThemedApp(),
    );
  }
}

/// Listens to both [ThemeController] (explicit user choice) and the
/// global [appBrightness] notifier (which AppColors reads from) so that
/// MaterialApp rebuilds with a fresh ThemeData whenever either changes —
/// covers the "System" mode case where the OS brightness changes while
/// the app is open, as well as an explicit Light/Dark selection.
class _ThemedApp extends StatefulWidget {
  const _ThemedApp();

  @override
  State<_ThemedApp> createState() => _ThemedAppState();
}

class _ThemedAppState extends State<_ThemedApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appBrightness.addListener(_onBrightnessChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appBrightness.removeListener(_onBrightnessChanged);
    super.dispose();
  }

  void _onBrightnessChanged() => setState(() {});

  @override
  void didChangePlatformBrightness() {
    final controller = context.read<ThemeController>();
    if (controller.mode == ThemeMode.system) {
      appBrightness.value = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agrilink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(appBrightness.value),
      home: const RootShell(),
    );
  }
}

/// Bottom-nav shell across five tabs. The landing screen is reachable as
/// its own tab, and also pushes detail screens directly when a role card
/// is tapped (see LandingScreen), since a first-time visitor won't know
/// to use the tab bar yet. "Owner" is a separate tab rather than nested
/// under Land, since it's a distinct role with its own data (owned
/// listings, inquiries) rather than a view of the same listings.
/// Profile, notifications, and community are reachable from within each
/// tab (dashboard quick actions, app bar icons) rather than crowding the
/// bottom nav with a 6th destination.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    LandingScreen(),
    ListingsScreen(),
    DashboardScreen(),
    MarketplaceScreen(),
    LandownerDashboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.grass_outlined), selectedIcon: Icon(Icons.grass), label: 'Land'),
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Farmer'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Soko'),
          NavigationDestination(icon: Icon(Icons.house_outlined), selectedIcon: Icon(Icons.house), label: 'Owner'),
        ],
      ),
    );
  }
}
