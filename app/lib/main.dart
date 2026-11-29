import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/folio_theme.dart';
import 'features/add_asset/add_asset_screen.dart';
import 'features/alerts/alerts_watchlist_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/settings_notifications_screen.dart';
import 'features/state/folio_state.dart';
import 'services/alerts/notification_service.dart';
import 'services/market/ticker_lookup_service.dart';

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

class FolioMainShell extends ConsumerStatefulWidget {
  const FolioMainShell({super.key});

  @override
  ConsumerState<FolioMainShell> createState() => _FolioMainShellState();
}

class _FolioMainShellState extends ConsumerState<FolioMainShell> {
  int _tabIndex = 0;

  void _openAddAsset({CatalogEntry? prefill}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(
            title: Text(ref.read(folioProvider).l10n.addAssetTitle),
          ),
          body: AddAssetScreen(
            prefillEntry: prefill,
            onSaved: () {
              Navigator.of(ctx).pop();
              setState(() => _tabIndex = 0);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(folioProvider).l10n;
    final screens = [
      HomeScreen(
        onOpenNotifications: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        ),
        onOpenAnalytics: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
        ),
      ),
      ExploreScreen(
        onQuickAddAsset: (entry) => _openAddAsset(prefill: entry),
      ),
      const WatchlistScreen(),
      const AlertsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_tabIndex]),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: FolioColors.primary,
              foregroundColor: Colors.white,
              onPressed: () => _openAddAsset(),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                l10n.navAdd,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore_rounded),
            label: l10n.isId ? 'Eksplor' : 'Explore',
          ),
          NavigationDestination(
            icon: const Icon(Icons.bookmark_border_rounded),
            selectedIcon: const Icon(Icons.bookmark_rounded),
            label: l10n.navWatchlist,
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications_none_rounded),
            selectedIcon: const Icon(Icons.notifications_active_rounded),
            label: l10n.navAlerts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
