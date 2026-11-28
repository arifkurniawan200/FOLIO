enum AppLanguage { id, en }

class FolioStrings {
  const FolioStrings(this.lang);
  final AppLanguage lang;

  bool get isId => lang == AppLanguage.id;

  // Navigation
  String get navHome => isId ? 'Home' : 'Home';
  String get navWatchlist => 'Watchlist';
  String get navAdd => isId ? 'Tambah' : 'Add';
  String get navAlerts => isId ? 'Alert' : 'Alerts';
  String get navSettings => isId ? 'Pengaturan' : 'Settings';

  // Onboarding
  String get skip => isId ? 'Lewati' : 'Skip';
  String get next => isId ? 'Lanjut' : 'Next';
  String get pickGoalCta =>
      isId ? 'Pilih Fokus Investasi' : 'Choose Investment Focus';
  String get startFolio =>
      isId ? 'Mulai Gunakan FOLIO' : 'Start Using FOLIO';
  String get goalStepTag => isId
      ? 'Langkah Terakhir • Tanpa Akun'
      : 'Final Step • No Account Required';
  String get goalTitle => isId
      ? 'Apa fokus investasimu saat ini?'
      : 'What is your investment focus?';
  String get goalSubtitle => isId
      ? 'Data portofolio hanya disimpan lokal di perangkat ini.'
      : 'Portfolio data is stored locally on this device only.';

  List<({String badge, String title, String desc})> get onboardingSlides => isId
      ? const [
          (
            badge: 'Tanpa Login',
            title: 'Semua asetmu dalam satu layar ringkas',
            desc:
                'Langsung pakai tanpa buat akun. Data tersimpan aman di perangkatmu sendiri (Local-First).',
          ),
          (
            badge: 'Real-Time',
            title: 'Nilai total & untung/rugi bergerak live',
            desc:
                'Pantau saham IDX, saham US, kripto, emas, hingga aset kustom dengan kurs IDR/USD otomatis.',
          ),
          (
            badge: 'Stop-Loss & Take-Profit',
            title: 'Notifikasi cerdas saat target tersentuh',
            desc:
                'Atur Trigger harga, Stop-Loss, Take-Profit, dan Trailing Stop agar tidak ketinggalan momentum.',
          ),
        ]
      : const [
          (
            badge: 'No Login',
            title: 'All your assets in one clean screen',
            desc:
                'Start tracking immediately without creating an account. Data stays local on your device.',
          ),
          (
            badge: 'Real-Time',
            title: 'Live portfolio value & profit/loss',
            desc:
                'Track IDX stocks, US stocks, crypto, gold, and custom assets with automatic IDR/USD FX.',
          ),
          (
            badge: 'Stop-Loss & Take-Profit',
            title: 'Smart alerts when targets are hit',
            desc:
                'Set Price Triggers, Stop-Loss, Take-Profit, and Trailing Stop alerts so you never miss a move.',
          ),
        ];

  List<({String id, String title, String sub})> get goals => isId
      ? const [
          (id: 'long', title: 'Jangka Panjang', sub: 'Bangun kekayaan bertahap'),
          (id: 'trade', title: 'Trading Aktif', sub: 'Pantau momentum, SL & TP'),
          (id: 'retire', title: 'Dana Pensiun', sub: 'Stabil & terukur'),
          (id: 'passive', title: 'Pendapatan Pasif', sub: 'Dividen & kupon rutin'),
        ]
      : const [
          (id: 'long', title: 'Long-Term', sub: 'Build wealth steadily'),
          (id: 'trade', title: 'Active Trading', sub: 'Track momentum, SL & TP'),
          (id: 'retire', title: 'Retirement', sub: 'Stable & measured'),
          (id: 'passive', title: 'Passive Income', sub: 'Dividends & coupons'),
        ];

  // Home
  String get totalPortfolioValue =>
      isId ? 'Total Nilai Portofolio' : 'Total Portfolio Value';
  String get today => isId ? 'Hari ini' : 'Today';
  String get allPortfolios => isId ? 'Semua Portofolio' : 'All Portfolios';
  String get pullToRefresh =>
      isId ? 'Tarik ke bawah untuk refresh' : 'Pull down to refresh';
  String yourAssets(int count) =>
      isId ? 'Aset Anda ($count)' : 'Your Assets ($count)';
  String activeAlertsLabel(int count) => isId
      ? 'Alert Aktif: $count rule SL/TP/Trigger'
      : 'Active Alerts: $count SL/TP/Trigger rules';
  String get emptyAssetsTitle => isId
      ? 'Belum ada aset di portofolio ini'
      : 'No assets in this portfolio yet';
  String get emptyAssetsSub => isId
      ? 'Tekan tombol + di bawah untuk menambah aset.'
      : 'Tap the + button below to add an asset.';

  // Watchlist & Alerts
  String get watchlistSub => isId
      ? 'Pantau aset incaran secara live sebelum membeli'
      : 'Monitor target assets live before buying';
  String get alertsTitle => isId ? 'Alert, SL & TP' : 'Alerts, SL & TP';
  String get alertsSub => isId
      ? 'Notifikasi otomatis saat target tersentuh'
      : 'Automatic notifications when targets hit';
  String get newRule => isId ? 'Rule Baru' : 'New Rule';
  String get quietHoursTitle =>
      isId ? 'Quiet Hours (22:00 – 06:00)' : 'Quiet Hours (22:00 – 06:00)';
  String get quietHoursSub => isId
      ? 'Tunda alert biasa di malam hari (Stop-Loss tetap masuk)'
      : 'Mute regular alerts at night (Stop-Loss still overrides)';

  // Add Asset
  String get addAssetTitle => isId ? 'Tambah Aset' : 'Add Asset';
  String get addAssetSub => isId
      ? 'Pilih aset populer atau masukkan aset kustom secara lokal'
      : 'Pick a popular asset or enter a custom asset locally';
  String get saveAsset => isId ? 'Simpan Aset' : 'Save Asset';

  // Settings
  String get settingsTitle => isId ? 'Pengaturan' : 'Settings';
  String get settingsSub => isId
      ? 'Mode Local-First (Tanpa Login) • Data tersimpan di perangkat'
      : 'Local-First (No Login) • Data stored on device';
  String get themeModeLabel => isId ? 'Tema Tampilan' : 'Appearance Theme';
  String get lightMode => isId ? 'Terang (Light)' : 'Light';
  String get darkMode => isId ? 'Gelap (Dark)' : 'Dark';
  String get languageLabel => isId ? 'Bahasa / Language' : 'Language';
  String get primaryCurrency =>
      isId ? 'Mata Uang Utama' : 'Primary Currency';
  String get liteModeTitle =>
      isId ? 'Mode Ringan (Hemat Baterai & RAM)' : 'Lightweight Mode (Battery Saver)';
  String get liteModeSub => isId
      ? 'Kurangi animasi flash tick & hemat polling jaringan'
      : 'Reduce tick animations & throttle background polling';
  String get biometricLockTitle =>
      isId ? 'Kunci Aplikasi Biometrik' : 'Biometric App Lock';
  String get biometricLockSub =>
      isId ? 'Opsional untuk privasi lokal' : 'Optional for local privacy';
  String get exportBackupTitle =>
      isId ? 'Export Backup (.folio.json)' : 'Export Backup (.folio.json)';
  String get exportBackupSub => isId
      ? 'Simpan cadangan portofolio ke Drive/lokal'
      : 'Save portfolio backup to Drive/local storage';
  String get restoreBackupTitle =>
      isId ? 'Restore Backup (.folio.json)' : 'Restore Backup (.folio.json)';
  String get importCsvTitle =>
      isId ? 'Impor Portofolio dari CSV' : 'Import Portfolio from CSV';
}
