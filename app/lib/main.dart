import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/folio_theme.dart';
import 'features/add_asset/add_asset_screen.dart';
import 'features/alerts/alerts_watchlist_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/settings_notifications_screen.dart';
import 'features/state/folio_state.dart';
import 'services/alerts/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await NotificationService.instance.registerBackgroundWorker();
  runApp(const ProviderScope(child: FolioApp()));
}

class FolioApp extends ConsumerWidget {
  const FolioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);

    return MaterialApp(
      title: 'FOLIO',
      debugShowCheckedModeBanner: false,
      theme: FolioTheme.light(),
      darkTheme: FolioTheme.dark(),
      themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: _buildRoot(state),
    );
  }

  Widget _buildRoot(FolioAppState state) {
    if (state.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.isLocked) {
      return const AppLockGateScreen();
    }
    if (!state.onboardingDone) {
      return const ZeroLoginOnboardingScreen();
    }
    return const FolioMainShell();
  }
}

class FolioMainShell extends StatefulWidget {
  const FolioMainShell({super.key});

  @override
  State<FolioMainShell> createState() => _FolioMainShellState();
}

class _FolioMainShellState extends State<FolioMainShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onOpenNotifications: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        ),
        onOpenAnalytics: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
        ),
      ),
      const WatchlistScreen(),
      AddAssetScreen(onSaved: () => setState(() => _tabIndex = 0)),
      const AlertsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Tambah',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            selectedIcon: Icon(Icons.notifications_active_rounded),
            label: 'Alert',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
