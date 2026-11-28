import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/folio_theme.dart';
import '../../data/services/app_lock_service.dart';
import '../state/folio_state.dart';

class ZeroLoginOnboardingScreen extends ConsumerStatefulWidget {
  const ZeroLoginOnboardingScreen({super.key});

  @override
  ConsumerState<ZeroLoginOnboardingScreen> createState() =>
      _ZeroLoginOnboardingScreenState();
}

class _ZeroLoginOnboardingScreenState
    extends ConsumerState<ZeroLoginOnboardingScreen> {
  int _step = 0;
  String _selectedGoal = 'long';

  static const _slides = [
    (
      badge: 'Tanpa Login',
      title: 'Semua asetmu dalam satu layar ringkas',
      desc:
          'Langsung pakai tanpa buat akun. Data tersimpan aman di perangkatmu sendiri (Local-First).',
      icon: Icons.layers_rounded,
    ),
    (
      badge: 'Real-Time',
      title: 'Nilai total & untung/rugi bergerak live',
      desc:
          'Pantau saham IDX, saham US, kripto, emas, hingga aset kustom dengan kurs IDR/USD otomatis.',
      icon: Icons.trending_up_rounded,
    ),
    (
      badge: 'Stop-Loss & Take-Profit',
      title: 'Notifikasi cerdas saat target tersentuh',
      desc:
          'Atur Trigger harga, Stop-Loss, Take-Profit, dan Trailing Stop agar tidak ketinggalan momentum.',
      icon: Icons.notifications_active_rounded,
    ),
  ];

  static const _goals = [
    ('long', 'Jangka Panjang', 'Bangun kekayaan bertahap'),
    ('trade', 'Trading Aktif', 'Pantau momentum, SL & TP'),
    ('retire', 'Dana Pensiun', 'Stabil & terukur'),
    ('passive', 'Pendapatan Pasif', 'Dividen & kupon rutin'),
  ];

  @override
  Widget build(BuildContext context) {
    final isGoalStep = _step >= _slides.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: isGoalStep ? _buildGoalStep() : _buildSlideStep(),
        ),
      ),
    );
  }

  Widget _buildSlideStep() {
    final slide = _slides[_step];
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: FolioColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'F',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'FOLIO',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _step = _slides.length),
              child: const Text('Lewati'),
            ),
          ],
        ),
        Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: FolioColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(slide.icon, size: 46, color: FolioColors.primary),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: FolioColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                slide.badge,
                style: const TextStyle(
                  color: FolioColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 23,
                    height: 1.25,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              slide.desc,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13.5,
                    height: 1.5,
                  ),
            ),
          ],
        ),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = _step == i;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 24 : 7,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? FolioColors.primary
                        : FolioColors.lightBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: FolioColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => setState(() => _step++),
                child: Text(
                  _step == _slides.length - 1
                      ? 'Pilih Fokus Investasi'
                      : 'Lanjut',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Langkah Terakhir • Tanpa Akun',
              style: TextStyle(
                color: FolioColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Apa fokus investasimu saat ini?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 23,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Data portofolio hanya disimpan lokal di perangkat ini.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        Column(
          children: _goals.map((g) {
            final active = _selectedGoal == g.$1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _selectedGoal = g.$1),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active
                          ? FolioColors.primary
                          : Theme.of(context).dividerColor,
                      width: active ? 1.8 : 1,
                    ),
                    color: active
                        ? FolioColors.primary.withValues(alpha: 0.06)
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            g.$3,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Icon(
                        active
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: active
                            ? FolioColors.primary
                            : FolioColors.lightSubtext,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FolioColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () =>
                ref.read(folioProvider.notifier).completeOnboarding(),
            child: const Text(
              'Mulai Gunakan FOLIO',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class AppLockGateScreen extends ConsumerStatefulWidget {
  const AppLockGateScreen({super.key});

  @override
  ConsumerState<AppLockGateScreen> createState() => _AppLockGateScreenState();
}

class _AppLockGateScreenState extends ConsumerState<AppLockGateScreen> {
  String _pin = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    final bioEnabled = await AppLockService.instance.isBiometricEnabled();
    if (!bioEnabled) return;
    final ok = await AppLockService.instance.authenticateBiometric();
    if (ok && mounted) {
      ref.read(folioProvider.notifier).unlockApp();
    }
  }

  Future<void> _onKeyPress(String k) async {
    if (k == '⌫') {
      if (_pin.isNotEmpty) {
        setState(() {
          _pin = _pin.substring(0, _pin.length - 1);
          _error = null;
        });
      }
      return;
    }
    if (_pin.length >= 6) return;
    final next = '$_pin$k';
    setState(() {
      _pin = next;
      _error = null;
    });
    if (next.length == 6) {
      final valid = await AppLockService.instance.verifyPin(next);
      if (valid) {
        ref.read(folioProvider.notifier).unlockApp();
      } else {
        setState(() {
          _pin = '';
          _error = 'PIN salah, silakan coba lagi';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline_rounded,
                size: 48, color: FolioColors.primary),
            const SizedBox(height: 12),
            const Text(
              'FOLIO Terkunci',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              _error ?? 'Masukkan PIN 6 digit atau gunakan biometrik',
              style: TextStyle(
                color: _error != null
                    ? FolioColors.negative
                    : FolioColors.lightSubtext,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (i) {
                final filled = i < _pin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? FolioColors.primary
                        : FolioColors.lightBorder,
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 240,
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫']
                      .map((k) {
                    if (k.isEmpty) {
                      return IconButton(
                        onPressed: _tryBiometric,
                        icon: const Icon(Icons.fingerprint_rounded,
                            color: FolioColors.primary, size: 28),
                      );
                    }
                    return FilledButton.tonal(
                      onPressed: () => _onKeyPress(k),
                      child: Text(
                        k,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
