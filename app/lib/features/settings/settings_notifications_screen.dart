import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/l10n/folio_strings.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../data/services/app_lock_service.dart';
import '../analytics/dividend_calendar_screen.dart';
import '../state/folio_state.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);
    final byCategory = <String, double>{};
    for (final a in state.assets) {
      final val = FolioFormatters.convertCurrency(
        a.marketValue,
        from: a.currency,
        to: state.currency,
        usdToIdrRate: state.usdToIdrRate,
      );
      byCategory[a.category.label] = (byCategory[a.category.label] ?? 0) + val;
    }

    const palette = [
      FolioColors.primary,
      FolioColors.positive,
      FolioColors.warning,
      FolioColors.purple,
      Color(0xFF0EA5E9),
      Color(0xFFEC4899),
    ];

    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);

    final slices = <AllocationSlice>[];
    for (var i = 0; i < entries.length; i++) {
      slices.add(AllocationSlice(
        label: entries[i].key,
        value: entries[i].value,
        color: palette[i % palette.length],
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Analitik Portofolio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alokasi per Kategori',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      AllocationDonutChart(slices: slices, size: 130),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: slices.map((s) {
                            final pct = total > 0 ? (s.value / total) * 100 : 0;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: s.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      s.label,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Text(
                                    '${pct.toStringAsFixed(1)}%',
                                    style: FolioTheme.tabularBase.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month_rounded,
                  color: FolioColors.positive),
              title: const Text(
                'Kalender Dividen & Kupon SBN',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: const Text(
                'Lihat estimasi passive income tahunan & jadwal pembagian',
                style: TextStyle(fontSize: 11.5),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const DividendCalendarScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(folioProvider);
    final notifier = ref.read(folioProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Notifikasi'),
        actions: [
          TextButton(
            onPressed: notifier.markAllNotificationsRead,
            child: const Text('Tandai Dibaca'),
          ),
        ],
      ),
      body: state.notifications.isEmpty
          ? const Center(
              child: Text('Belum ada notifikasi terpicu.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.notifications.length,
              itemBuilder: (_, i) {
                final n = state.notifications[i];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.notifications_active_rounded,
                      color: n.isRead
                          ? FolioColors.lightSubtext
                          : FolioColors.primary,
                    ),
                    title: Text(
                      n.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    subtitle: Text(n.body, style: const TextStyle(fontSize: 12)),
                  ),
                );
              },
            ),
    );
  }
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _bioEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadLockStatus();
  }

  Future<void> _loadLockStatus() async {
    final bio = await AppLockService.instance.isBiometricEnabled();
    if (mounted) setState(() => _bioEnabled = bio);
  }

  Future<void> _exportJson() async {
    final jsonText = await ref.read(folioProvider.notifier).exportBackupJson();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/folio_backup.folio.json');
    await file.writeAsString(jsonText);
    await Share.shareXFiles([XFile(file.path)], text: 'FOLIO Portfolio Backup');
  }

  Future<void> _importJson() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    if (picked == null || picked.files.single.path == null) return;
    final raw = await File(picked.files.single.path!).readAsString();
    final count = await ref.read(folioProvider.notifier).importBackupJson(raw);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil memulihkan $count aset dari backup.')),
      );
    }
  }

  Future<void> _importCsv() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (picked == null || picked.files.single.path == null) return;
    final raw = await File(picked.files.single.path!).readAsString();
    final count = await ref.read(folioProvider.notifier).importCsvAssets(raw);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil mengimpor $count aset dari CSV.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(folioProvider);
    final notifier = ref.read(folioProvider.notifier);
    final l10n = state.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text(l10n.settingsTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          l10n.settingsSub,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                title: Text(l10n.languageLabel),
                trailing: SegmentedButton<AppLanguage>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: AppLanguage.id, label: Text('ID')),
                    ButtonSegment(value: AppLanguage.en, label: Text('EN')),
                  ],
                  selected: {state.language},
                  onSelectionChanged: (sel) => notifier.setLanguage(sel.first),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.themeModeLabel),
                trailing: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l10n.lightMode, style: const TextStyle(fontSize: 11.5)),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(l10n.darkMode, style: const TextStyle(fontSize: 11.5)),
                    ),
                  ],
                  selected: {state.darkMode},
                  onSelectionChanged: (sel) => notifier.setDarkMode(sel.first),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(l10n.liteModeTitle),
                subtitle: Text(l10n.liteModeSub),
                value: state.liteMode,
                onChanged: (_) => notifier.toggleLiteMode(),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.primaryCurrency),
                trailing: Text(
                  state.currency.name.toUpperCase(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: FolioColors.primary),
                ),
                onTap: notifier.toggleCurrency,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(l10n.biometricLockTitle),
                subtitle: Text(l10n.biometricLockSub),
                value: _bioEnabled,
                onChanged: (v) async {
                  await AppLockService.instance.setBiometricEnabled(v);
                  setState(() => _bioEnabled = v);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file_rounded,
                    color: FolioColors.primary),
                title: Text(l10n.exportBackupTitle),
                subtitle: Text(l10n.exportBackupSub),
                onTap: _exportJson,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore_rounded,
                    color: FolioColors.positive),
                title: Text(l10n.restoreBackupTitle),
                onTap: _importJson,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.table_chart_outlined,
                    color: FolioColors.warning),
                title: Text(l10n.importCsvTitle),
                onTap: _importCsv,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/folio_logo.png',
                  width: 40,
                  height: 40,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'FOLIO v1.2 • All Your Assets. Real-Time. Zero Login.',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/qubalabs_logo.png',
                      width: 22,
                      height: 22,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Crafted by QubaLabs',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
