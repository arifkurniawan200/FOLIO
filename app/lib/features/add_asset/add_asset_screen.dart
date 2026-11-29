import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/folio_models.dart';
import '../../services/market/ticker_lookup_service.dart';
import '../state/folio_state.dart';

class AddAssetScreen extends ConsumerStatefulWidget {
  const AddAssetScreen({
    super.key,
    required this.onSaved,
    this.prefillEntry,
  });

  final VoidCallback onSaved;
  final CatalogEntry? prefillEntry;

  @override
  ConsumerState<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends ConsumerState<AddAssetScreen> {
  final _tickerCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _sectorCtrl = TextEditingController(text: 'Umum');
  final _qtyCtrl = TextEditingController();
  final _buyPriceCtrl = TextEditingController();
  final _platformCtrl = TextEditingController(text: 'Stockbit');

  AssetCategory _category = AssetCategory.sahamIdx;
  CurrencyCode _currency = CurrencyCode.idr;
  String _portfolioId = 'long-term';
  bool _verifying = false;
  String? _verifyMessage;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefillEntry != null) {
      _applyCatalogEntry(widget.prefillEntry!);
    }
  }

  void _applyCatalogEntry(CatalogEntry entry) {
    _tickerCtrl.text = entry.ticker;
    _nameCtrl.text = entry.name;
    _sectorCtrl.text = entry.sector;
    _category = entry.category;
    _currency = entry.currency;
    _platformCtrl.text = entry.defaultPlatform;
    _buyPriceCtrl.text = entry.defaultPrice.toString();
    _isVerified = true;
    _verifyMessage = 'Terverifikasi (${entry.sector})';
  }

  @override
  void dispose() {
    _tickerCtrl.dispose();
    _nameCtrl.dispose();
    _sectorCtrl.dispose();
    _qtyCtrl.dispose();
    _buyPriceCtrl.dispose();
    _platformCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyTicker() async {
    final ticker = _tickerCtrl.text.trim().toUpperCase();
    if (ticker.isEmpty) return;
    setState(() {
      _verifying = true;
      _verifyMessage = null;
    });

    final result = await TickerLookupService().verifyAndAutoFill(
      ticker,
      categoryHint: _category,
    );

    if (!mounted) return;
    setState(() {
      _verifying = false;
      if (result != null && result.verified) {
        _isVerified = true;
        _tickerCtrl.text = result.ticker;
        _nameCtrl.text = result.name;
        _sectorCtrl.text = result.sector;
        _category = result.category;
        _currency = result.currency;
        _buyPriceCtrl.text = result.currentPrice >= 100
            ? result.currentPrice.toStringAsFixed(0)
            : result.currentPrice.toStringAsFixed(2);
        _verifyMessage =
            'Terverifikasi via ${result.source} • ${result.sector}';
      } else {
        _isVerified = false;
        _verifyMessage =
            'Ticker "$ticker" tidak ditemukan di bursa. Anda tetap bisa simpan sebagai Aset Kustom.';
      }
    });
  }

  Future<void> _save() async {
    final ticker = _tickerCtrl.text.trim().toUpperCase();
    final qty = double.tryParse(_qtyCtrl.text) ?? 0;
    final price = double.tryParse(_buyPriceCtrl.text) ?? 0;
    if (ticker.isEmpty || qty <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Lengkapi ticker, jumlah, dan harga beli.')),
      );
      return;
    }

    final asset = Asset(
      id: 'asset-${const Uuid().v4()}',
      portfolioId: _portfolioId,
      ticker: ticker,
      name: _nameCtrl.text.trim().isEmpty ? ticker : _nameCtrl.text.trim(),
      category: _category,
      sector: _sectorCtrl.text.trim().isEmpty
          ? 'Umum'
          : _sectorCtrl.text.trim(),
      platform: _platformCtrl.text.trim().isEmpty
          ? 'Manual'
          : _platformCtrl.text.trim(),
      qty: qty,
      unit: _category == AssetCategory.kripto
          ? ticker
          : _category == AssetCategory.emas
              ? 'gram'
              : 'lembar',
      avgBuyPrice: price,
      currentPrice: price,
      prevClosePrice: price,
      currency: _currency,
      isCustom: _category == AssetCategory.asetKustom ||
          _category == AssetCategory.properti ||
          _category == AssetCategory.deposito,
      history: [price],
      updatedAt: DateTime.now(),
    );

    await ref.read(folioProvider.notifier).addAsset(asset);
    if (!mounted) return;
    _tickerCtrl.clear();
    _nameCtrl.clear();
    _qtyCtrl.clear();
    _buyPriceCtrl.clear();
    setState(() {
      _isVerified = false;
      _verifyMessage = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$ticker ditambahkan ke portofolio!')),
    );
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(folioProvider);
    final portfolios = state.portfolios;
    final l10n = state.l10n;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text(l10n.addAssetTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          l10n.addAssetSub,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),

        // Popular Quick Chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TickerLookupService.popularSuggestions().take(6).map((tpl) {
            return ActionChip(
              label: Text('${tpl.ticker} • ${tpl.sector}'),
              onPressed: () => setState(() => _applyCatalogEntry(tpl)),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Ticker Input + Live Verify Button
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tickerCtrl,
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) {
                  if (_isVerified || _verifyMessage != null) {
                    setState(() {
                      _isVerified = false;
                      _verifyMessage = null;
                    });
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Ticker / Kode (mis. BBCA, NVDA, BTC)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 54,
              child: FilledButton.tonal(
                onPressed: _verifying ? null : _verifyTicker,
                child: _verifying
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.isId ? 'Verifikasi' : 'Verify'),
              ),
            ),
          ],
        ),

        if (_verifyMessage != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: (_isVerified ? FolioColors.positive : FolioColors.warning)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  _isVerified
                      ? Icons.verified_rounded
                      : Icons.info_outline_rounded,
                  size: 16,
                  color:
                      _isVerified ? FolioColors.positive : FolioColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _verifyMessage!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _isVerified
                          ? FolioColors.positive
                          : FolioColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),

        DropdownButtonFormField<AssetCategory>(
          initialValue: _category,
          decoration: const InputDecoration(
            labelText: 'Kategori Aset',
            border: OutlineInputBorder(),
          ),
          items: AssetCategory.values
              .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() {
                _category = v;
                _currency =
                    (v == AssetCategory.kripto || v == AssetCategory.sahamUs)
                        ? CurrencyCode.usd
                        : CurrencyCode.idr;
              });
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Aset (Auto-Fill)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _sectorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sektor',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Unit',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _buyPriceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga Beli (${_currency.name.toUpperCase()})',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (portfolios.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: portfolios.any((p) => p.id == _portfolioId)
                ? _portfolioId
                : portfolios.first.id,
            decoration: const InputDecoration(
              labelText: 'Simpan ke Portofolio',
              border: OutlineInputBorder(),
            ),
            items: portfolios
                .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _portfolioId = v);
            },
          ),
        const SizedBox(height: 12),
        TextField(
          controller: _platformCtrl,
          decoration: const InputDecoration(
            labelText: 'Platform / Broker',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FolioColors.primary),
            onPressed: _save,
            child: Text(
              l10n.saveAsset,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
