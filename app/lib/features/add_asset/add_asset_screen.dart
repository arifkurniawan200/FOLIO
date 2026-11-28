import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/folio_models.dart';
import '../state/folio_state.dart';

class AddAssetScreen extends ConsumerStatefulWidget {
  const AddAssetScreen({super.key, required this.onSaved});
  final VoidCallback onSaved;

  @override
  ConsumerState<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends ConsumerState<AddAssetScreen> {
  final _tickerCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _buyPriceCtrl = TextEditingController();
  final _platformCtrl = TextEditingController(text: 'Stockbit');

  AssetCategory _category = AssetCategory.sahamIdx;
  CurrencyCode _currency = CurrencyCode.idr;
  String _portfolioId = 'long-term';

  static const _quickTemplates = [
    ('BBCA', 'Bank Central Asia Tbk', AssetCategory.sahamIdx, CurrencyCode.idr, 'Stockbit', 10125.0),
    ('BTC', 'Bitcoin', AssetCategory.kripto, CurrencyCode.usd, 'Binance', 94250.0),
    ('NVDA', 'NVIDIA Corp', AssetCategory.sahamUs, CurrencyCode.usd, 'Pluang', 141.8),
    ('ANTM-AU', 'Emas Antam LM', AssetCategory.emas, CurrencyCode.idr, 'Brankas LM', 1565000.0),
  ];

  @override
  void dispose() {
    _tickerCtrl.dispose();
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _buyPriceCtrl.dispose();
    _platformCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ticker = _tickerCtrl.text.trim().toUpperCase();
    final qty = double.tryParse(_qtyCtrl.text) ?? 0;
    final price = double.tryParse(_buyPriceCtrl.text) ?? 0;
    if (ticker.isEmpty || qty <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi ticker, jumlah, dan harga beli.')),
      );
      return;
    }

    final asset = Asset(
      id: 'asset-${const Uuid().v4()}',
      portfolioId: _portfolioId,
      ticker: ticker,
      name: _nameCtrl.text.trim().isEmpty ? ticker : _nameCtrl.text.trim(),
      category: _category,
      sector: 'Umum',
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
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickTemplates.map((tpl) {
            return ActionChip(
              label: Text('${tpl.$1} • ${tpl.$3.label}'),
              onPressed: () {
                setState(() {
                  _tickerCtrl.text = tpl.$1;
                  _nameCtrl.text = tpl.$2;
                  _category = tpl.$3;
                  _currency = tpl.$4;
                  _platformCtrl.text = tpl.$5;
                  _buyPriceCtrl.text = tpl.$6.toString();
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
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
                _currency = (v == AssetCategory.kripto || v == AssetCategory.sahamUs)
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
              child: TextField(
                controller: _tickerCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Ticker / Kode',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Aset',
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
            child: const Text(
              'Simpan Aset',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
