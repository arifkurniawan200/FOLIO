import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/folio_strings.dart';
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

  @override
  Widget build(BuildContext context) {
    final slideCount = ref.watch(folioProvider).l10n.onboardingSlides.length;
    final isGoalStep = _step >= slideCount;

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
    final state = ref.watch(folioProvider);
    final l10n = state.l10n;
    final slides = l10n.onboardingSlides;
    final slide = slides[_step];
    const icons = [
      Icons.layers_rounded,
      Icons.trending_up_rounded,
      Icons.notifications_active_rounded,
    ];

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
            Row(
              children: [
                TextButton(
                  onPressed: () => ref.read(folioProvider.notifier).setLanguage(
                        state.language == AppLanguage.id
                            ? AppLanguage.en
                            : AppLanguage.id,
                      ),
                  child: Text(
                    state.language == AppLanguage.id ? 'EN' : 'ID',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _step = slides.length),
                  child: Text(l10n.skip),
                ),
              ],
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
              child: Icon(icons[_step], size: 46, color: FolioColors.primary),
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
              children: List.generate(slides.length, (i) {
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
                  _step == slides.length - 1 ? l10n.pickGoalCta : l10n.next,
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
    final l10n = ref.watch(folioProvider).l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.goalStepTag,
              style: const TextStyle(
                color: FolioColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.goalTitle,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 23,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.goalSubtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        Column(
          children: l10n.goals.map((g) {
            final active = _selectedGoal == g.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _selectedGoal = g.id),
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
                            g.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            g.sub,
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
            child: Text(
              l10n.startFolio,
              style: const TextStyle(fontWeight: FontWeight.w700),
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
