import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core_constants.dart';
import '../core_ui_utils.dart';
import '../core_utils.dart';
import '../widgets/period_filter_panel.dart';
import 'msi_journal_header.dart';
import 'msi_service.dart';

class MsiScreen extends StatefulWidget {
  const MsiScreen({super.key, this.service});
  final MsiService? service;

  @override
  State<MsiScreen> createState() => _MsiScreenState();
}

class _MsiScreenState extends State<MsiScreen> {
  bool _loading = false;
  bool _argsApplied = false;
  bool _isEdit = false;
  late String _month;
  late String _year;

  late final Map<String, TextEditingController> _controllers;
  late final _service = widget.service ?? MsiService();

  static final Map<String, double> _defaults = {
    'coin_quantum_liquid': 1331,
    'coin_navi_nifty': 1331,
    'coin_invesco_small': 1331,
    'coin_axis_nifty': 1331,
    'coin_birla_nifty': 1331,
    'coin_dsp_nifty': 1331,
    'coin_edelweiss_bond': 1331,
    'coin_canara_small': 6655,
    'coin_quant_small': 0,
    'coin_birla_psu': 0,
    'coin_power_grid': 0,
    'nps_tier1': 5500,
    'nps_tier2': 0,
    'ssa_account': 2500,
    'ppf_account': 10000,
    'nsc_account': 0,
    'nj_dsp_midcap': 0,
    'nj_axis_midcap': 0,
    'nj_invesco_midcap': 0,
    'nj_kotak_emerging': 0,
    'nj_nippon_growth': 0,
    'ind_jio_flexi': 0,
    'ind_bandhan_small': 0,
    'ind_ntpc_green': 0,
  };

  static final List<_FieldSpec> _sections = [
    _FieldSpec(
      title: 'Zerodha Coin',
      icon: Icons.currency_rupee,
      fields: [
        _FieldItem('coin_quantum_liquid', 'Quantum Liquid Debt Fund Max -10%'),
        _FieldItem('coin_navi_nifty', 'Navi Nifty 50 Index Funds'),
        _FieldItem('coin_invesco_small', 'Invesco India Small Cap Fund'),
        _FieldItem('coin_axis_nifty', 'Axis Nifty 100 Index Fund'),
        _FieldItem('coin_birla_nifty', 'Aditya Birla Sun Life Nifty 50 Index'),
        _FieldItem('coin_dsp_nifty', 'DSP Nifty 50 Index Fund'),
        _FieldItem('coin_edelweiss_bond', 'EdelWeiss Bharat Bond FOF - Apr 2031'),
      ],
    ),
    _FieldSpec(
      title: 'Groww',
      icon: Icons.eco,
      fields: [
        _FieldItem('coin_canara_small', 'Canara Robeco Small Cap Fund Direct'),
        _FieldItem('coin_quant_small', 'Quant Small Cap Fund Direct Plan[Lum-sum]'),
        _FieldItem('coin_birla_psu', 'Aditya Birla Sun Life PSU Equity Direct[Lum-sum]'),
        _FieldItem('coin_power_grid', 'Power Grid Corp(Stock)'),
      ],
    ),
    _FieldSpec(
      title: 'Govt. Schemes',
      icon: Icons.account_balance,
      fields: [
        _FieldItem('nps_tier1', 'NPS Tier - 1'),
        _FieldItem('nps_tier2', 'NPS Tier - 2'),
        _FieldItem('ssa_account', 'Sukanya Samriddhi Account (SSA)'),
        _FieldItem('ppf_account', 'PPF'),
        _FieldItem('nsc_account', 'National Savings Certificate (NSC)'),
      ],
    ),
    _FieldSpec(
      title: 'NJ Wealth',
      icon: Icons.work,
      fields: [
        _FieldItem('nj_dsp_midcap', 'Dsp Midcap'),
        _FieldItem('nj_axis_midcap', 'Axis Midcap'),
        _FieldItem('nj_invesco_midcap', 'Invesco Midcap'),
        _FieldItem('nj_kotak_emerging', 'Kotak Emerging'),
        _FieldItem('nj_nippon_growth', 'Nippon Growth'),
      ],
    ),
    _FieldSpec(
      title: 'INDMoney',
      icon: Icons.show_chart,
      fields: [
        _FieldItem('ind_jio_flexi', 'JioBlackRock Flexi Cap Fund'),
        _FieldItem('ind_bandhan_small', 'Bandhan Small Cap Fund'),
        _FieldItem('ind_ntpc_green', 'NTPC Green Stock'),
      ],
    ),
  ];

  static const _editMapping = {
    'quantum_liquid': 'coin_quantum_liquid',
    'navi_nifty': 'coin_navi_nifty',
    'invesco_small': 'coin_invesco_small',
    'axis_nifty': 'coin_axis_nifty',
    'birla_nifty': 'coin_birla_nifty',
    'dsp_nifty': 'coin_dsp_nifty',
    'edelweiss_bond': 'coin_edelweiss_bond',
    'canara_small': 'coin_canara_small',
    'quant_small': 'coin_quant_small',
    'birla_psu': 'coin_birla_psu',
    'power_grid': 'coin_power_grid',
    'ssa': 'ssa_account',
    'ppf': 'ppf_account',
    'nsc': 'nsc_account',
    'nsc_account': 'nsc_account',
    'NSC': 'nsc_account',
    'National Savings Certificate (NSC)': 'nsc_account',
    'national savings certificate (nsc)': 'nsc_account',
  };

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = ktMonths[now.month - 1];
    _year = '${now.year}';
    _controllers = {
      for (final field in _allKeys) field: TextEditingController(),
    };
    _loadDefaults();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsApplied) return;
    _argsApplied = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) _applyEditData(args);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  static Iterable<String> get _allKeys => {
    ..._sections.expand((s) => s.fields).map((f) => f.key),
  };

  void _loadDefaults() {
    for (final c in _controllers.values) {
      c.clear();
    }
    for (final e in _defaults.entries) {
      if (_controllers.containsKey(e.key)) {
        _controllers[e.key]!.text =
            e.value == 0 ? '0' : e.value.toStringAsFixed(0);
      }
    }
    setState(() {});
  }

  void _applyEditData(Map<String, dynamic> row) {
    _isEdit = true;
    _month = (row['month'] ?? _month).toString();
    _year = (row['year'] ?? _year).toString();
    _loadDefaults();
    for (final entry in row.entries) {
      final rawKey = entry.key.trim();
      final lowKey = rawKey.toLowerCase();
      String key = _editMapping[rawKey] ?? _editMapping[lowKey] ?? entry.key;
      if (!_controllers.containsKey(key)) {
        if (lowKey == 'nsc' || lowKey.contains('national savings certificate')) {
          key = 'nsc_account';
        } else if (lowKey == 'ppf') {
          key = 'ppf_account';
        } else if (lowKey == 'ssa') {
          key = 'ssa_account';
        }
      }
      final ctrl = _controllers[key];
      if (ctrl == null) {
        continue;
      }
      final n = double.tryParse('${entry.value}');
      if (n != null) {
        ctrl.text = n.toStringAsFixed(0);
      }
    }
    setState(() {});
  }

  void _changeMonth(int offset) {
    int mi = ktMonths.indexOf(_month);
    int yr = int.tryParse(_year) ?? getIndiaTime().year;
    mi += offset;
    if (mi < 0) {
      mi = 11;
      yr--;
    } else if (mi > 11) {
      mi = 0;
      yr++;
    }
    if (yr >= 2020 && yr <= getIndiaTime().year) {
      setState(() {
        _month = ktMonths[mi];
        _year = yr.toString();
      });
    }
  }

  double _parse(String value) =>
      double.tryParse(value.replaceAll(RegExp(r'[^0-9.-]'), '')) ?? 0;
  String _fmt(double value) => NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹ ',
    decimalDigits: 2,
  ).format(value);

  List<_FieldItem> get _activeFields =>
      _sections.expand((s) => s.fields).toList();

  double get _total {
    double t = 0.0;
    for (final f in _activeFields) {
      t += _parse(_controllers[f.key]!.text);
    }
    return t;
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    final body = <String, dynamic>{
      'type': 'msi',
      'action': _isEdit ? 'update' : 'add',
      'month': _month,
      'year': _year,
    };
    for (final f in _activeFields) {
      body[f.key] = _parse(_controllers[f.key]!.text);
    }
    try {
      await _service.saveData(body);
      if (mounted) {
        _showToast('Investment details saved for $_month $_year.');
      }
    } catch (e) {
      if (mounted) _showToast('Failed to save data: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              isError ? scheme.errorContainer : scheme.inverseSurface,
          content: Text(
            message,
            style: TextStyle(
              color:
                  isError ? scheme.onErrorContainer : scheme.onInverseSurface,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        backgroundColor: isDark ? ktBgDark.withValues(alpha: 0.9) : Colors.white,
        elevation: 0,
        titleSpacing: 12,
        leadingWidth: 44,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MSI',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? ktTextWhite : Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Monthly Savings Investment',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? ktTextGray400 : Colors.black54,
                fontSize: 9,
              ),
            ),
          ],
        ),
        actions: [
          Tooltip(
            message: 'MSI Reports',
            child: ktHeaderIcon(
              Icons.bar_chart_rounded,
              () => Navigator.pushNamed(context, '/report/msi'),
              context: context,
              iconColor: isDark ? ktWhite70 : Colors.black87,
            ),
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: 'Home',
            child: ktHeaderIcon(
              Icons.home_rounded,
              () => Navigator.pop(context),
              context: context,
              iconColor: isDark ? ktWhite70 : Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color:
                isDark
                    ? ktBorderWhite10
                    : Colors.black.withValues(alpha: 0.08),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: IgnorePointer(
                ignoring: _loading,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PeriodFilterPanel(
                              month: _month,
                              year: int.tryParse(_year) ?? getIndiaTime().year,
                              title: 'CONTRIBUTION PERIOD',
                              monthKey: const ValueKey('Month'),
                              yearKey: const ValueKey('Year'),
                              onMonthChanged:
                                  (value) => setState(() => _month = value),
                              onYearChanged:
                                  (value) =>
                                      setState(() => _year = value.toString()),
                              onPrevious: () => _changeMonth(-1),
                              onRefresh: () => _loadDefaults(),
                              onNext: () => _changeMonth(1),
                            ),
                            const SizedBox(height: 28),
                            const JournalKicker('Platform ledger'),
                            const SizedBox(height: 4),
                            const Divider(height: 1),
                            for (final section in _sections)
                              _buildSection(
                                section,
                                initiallyExpanded: section == _sections.first,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildSaveBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(_FieldSpec section, {required bool initiallyExpanded}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtotal = section.fields.fold<double>(
      0,
      (sum, f) => sum + _parse(_controllers[f.key]!.text),
    );
    return Column(
      children: [
        ExpansionTile(
          key: ValueKey(section.title),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(section.icon, size: 16, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${section.fields.length} investments · ${_fmt(subtotal)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Column(
                children: [
                  for (final field in section.fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              field.label,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 44,
                              child: TextField(
                                key: ValueKey(field.key),
                                controller: _controllers[field.key],
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  filled: true,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildSaveBar() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: isDark ? ktBgDark : Colors.white,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TOTAL',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _fmt(_total),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _save,
              icon:
                  _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
              label: Text(_isEdit ? 'Update Entry' : 'Save Entry'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldSpec {
  final String title;
  final IconData? icon;
  final List<_FieldItem> fields;
  const _FieldSpec({
    required this.title,
    required this.icon,
    required this.fields,
  });
}

class _FieldItem {
  final String key;
  final String label;
  const _FieldItem(this.key, this.label);
}
