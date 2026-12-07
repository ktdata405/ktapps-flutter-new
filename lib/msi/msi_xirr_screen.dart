import 'package:flutter/material.dart';
import '../core_constants.dart';
import '../core_ui_utils.dart';
import 'msi_service.dart';

class MsiXirrScreen extends StatefulWidget {
  const MsiXirrScreen({super.key, this.service});
  final MsiService? service;

  @override
  State<MsiXirrScreen> createState() => _MsiXirrScreenState();
}

class _MsiXirrScreenState extends State<MsiXirrScreen> {
  late final _service = widget.service ?? MsiService();
  bool _loading = true;
  bool _saving = false;

  static const Map<String, List<MapEntry<String, String>>> _sections = {
    'Mutual Funds': [
      MapEntry('mutual_funds', 'All Mutual Funds XIRR'),
      MapEntry('indmoney_mf', 'INDMoney Mutual Funds XIRR'),
    ],
    'Stocks': [
      MapEntry('coin_power_grid', 'Power Grid Corp (Stock)'),
      MapEntry('ind_ntpc_green', 'NTPC Green Stock'),
    ],
    'Government Schemes': [
      MapEntry('ppf_account', 'PPF'),
      MapEntry('ssa_account', 'Sukanya Samriddhi Account (SSA)'),
      MapEntry('nps_tier1', 'NPS Tier - 1'),
      MapEntry('nps_tier2', 'NPS Tier - 2'),
      MapEntry('nsc_account', 'National Savings Certificate (NSC)'),
    ],
  };

  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await _service.fetchXirr();
      final List<dynamic> list = (res is Map ? res['data'] : res) ?? [];
      final xirrMap = <String, double>{};
      for (final e in list) {
        if (e is Map) {
          final k = e['key']?.toString() ?? '';
          final x = double.tryParse(e['xirr']?.toString() ?? '') ?? 0.0;
          if (k.isNotEmpty) xirrMap[k] = x;
        }
      }

      _controllers.clear();
      for (final section in _sections.values) {
        for (final entry in section) {
          final defVal =
              entry.key == 'ppf_account'
                  ? 7.1
                  : entry.key == 'nsc_account'
                      ? 7.7
                      : entry.key == 'ssa_account'
                          ? 8.2
                          : 12.0;
          final fallback =
              entry.key == 'indmoney_mf'
                  ? (xirrMap['mutual_funds'] ?? 12.0)
                  : defVal;
          final val = xirrMap[entry.key] ?? fallback;
          _controllers[entry.key] = TextEditingController(
            text: val.toStringAsFixed(1),
          );
        }
      }

      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ktShowCustomToast(context, 'Failed to load XIRR data: $e');
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final items = <Map<String, dynamic>>[];
      for (final sectionEntry in _sections.entries) {
        final categoryName = sectionEntry.key;
        for (final entry in sectionEntry.value) {
          final text = _controllers[entry.key]?.text ?? '0';
          final xirr = double.tryParse(text) ?? 0.0;
          items.add({
            'key': entry.key,
            'name': entry.value,
            'category': categoryName,
            'xirr': xirr,
          });
        }
      }
      await _service.saveXirr(items);
      if (!mounted) return;
      setState(() => _saving = false);
      ktShowCustomToast(context, 'XIRR rates saved successfully!');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ktShowCustomToast(context, 'Failed to save XIRR rates: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? ktBgDark : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Add XIRR'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_rounded),
            onPressed: _saving ? null : _save,
            tooltip: 'Save XIRR',
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ktCcEmiPrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Configure XIRR for All Mutual Funds and INDMoney Mutual Funds, and individual XIRR/return rates for each Stock and Government Scheme.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final sectionEntry in _sections.entries) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          sectionEntry.key.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: isDark ? ktTextGray400 : Colors.black54,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: Divider(thickness: 1.5)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final entry in sectionEntry.value)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? ktCardBg : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark ? ktBorderWhite10 : Colors.black12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.value,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 100,
                              child: TextField(
                                controller: _controllers[entry.key],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: ktEmerald,
                                ),
                                decoration: const InputDecoration(
                                  suffixText: '%',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ktCcEmiPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _saving ? null : _save,
                    icon:
                        _saving
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : const Icon(Icons.save_rounded),
                    label: const Text(
                      'Save XIRR Rates',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
    );
  }
}
