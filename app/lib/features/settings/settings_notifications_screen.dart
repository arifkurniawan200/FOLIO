import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/folio_charts.dart';
import '../../data/services/app_lock_service.dart';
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text('Pengaturan', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Mode Local-First (Tanpa Login) • Data tersimpan di perangkat',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Mode Gelap (Dark Mode)'),
                value: state.darkMode,
                onChanged: (_) => notifier.toggleDarkMode(),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Mata Uang Utama'),
                trailing: Text(
                  state.currency.name.toUpperCase(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: FolioColors.primary),
                ),
                onTap: notifier.toggleCurrency,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Kunci Aplikasi Biometrik'),
                subtitle: const Text('Opsional untuk privasi lokal'),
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
                title: const Text('Export Backup (.folio.json)'),
                subtitle: const Text('Simpan cadangan portofolio ke Drive/lokal'),
                onTap: _exportJson,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore_rounded,
                    color: FolioColors.positive),
                title: const Text('Restore Backup (.folio.json)'),
                onTap: _importJson,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.table_chart_outlined,
                    color: FolioColors.warning),
                title: const Text('Impor Portofolio dari CSV'),
                onTap: _importCsv,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
