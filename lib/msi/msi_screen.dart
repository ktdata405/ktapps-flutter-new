import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core_constants.dart';
import 'msi_journal_header.dart';
import 'msi_service.dart';

class MsiScreen extends StatefulWidget {
  const MsiScreen({super.key, this.service});
  final MsiService? service;

  @override
  State<MsiScreen> createState() => _MsiScreenState();
}

class _MsiScreenState extends State<MsiScreen> {
  final _years = ktYears;

  bool _loading = false;
  bool _argsApplied = false;
  bool _isEdit = false;
  String _user = 'Kalyan';
  late String _month;
  late String _year;

  late final Map<String, TextEditingController> _controllers;
  late final _service = widget.service ?? MsiService();

  static final Map<String, Map<String, double>> _defaults = {
    'Kalyan': {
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
    },
    'Layan': {'ind_jio_flexi': 0, 'ind_bandhan_small': 0, 'ind_ntpc_green': 0},
  };

  static final Map<String, List<_FieldSpec>> _sections = {
    'Kalyan': [
      _FieldSpec(
        title: 'Zerodha Coin',
        icon: Icons.currency_rupee,
        fields: [
          _FieldItem(
            'coin_quantum_liquid',
            'Quantum Liquid Debt Fund Max -10%',
          ),
          _FieldItem('coin_navi_nifty', 'Navi Nifty 50 Index Funds'),
          _FieldItem('coin_invesco_small', 'Invesco India Small Cap Fund'),
          _FieldItem('coin_axis_nifty', 'Axis Nifty 100 Index Fund'),
          _FieldItem(
            'coin_birla_nifty',
            'Aditya Birla Sun Life Nifty 50 Index',
          ),
          _FieldItem('coin_dsp_nifty', 'DSP Nifty 50 Index Fund'),
          _FieldItem(
            'coin_edelweiss_bond',
            'EdelWeiss Bharat Bond FOF - Apr 2031',
          ),
        ],
      ),
      _FieldSpec(
        title: 'Groww',
        icon: Icons.eco,
        fields: [
          _FieldItem(
            'coin_canara_small',
            'Canara Robeco Small Cap Fund Direct',
          ),
          _FieldItem(
            'coin_quant_small',
            'Quant Small Cap Fund Direct Plan[Lum-sum]',
          ),
          _FieldItem(
            'coin_birla_psu',
            'Aditya Birla Sun Life PSU Equity Direct[Lum-sum]',
          ),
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
    ],
    'Layan': [
      _FieldSpec(
        title: 'INDMoney',
        icon: Icons.show_chart,
        fields: [
          _FieldItem('ind_jio_flexi', 'JioBlackRock Flexi Cap Fund'),
          _FieldItem('ind_bandhan_small', 'Bandhan Small Cap Fund'),
          _FieldItem('ind_ntpc_green', 'NTPC Green Stock'),
        ],
      ),
    ],
  };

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
    _loadDefaultsForUser(_user);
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
    ..._sections.values
        .expand((s) => s)
        .expand((s) => s.fields)
        .map((f) => f.key),
    'nj_dsp_midcap',
    'nj_axis_midcap',
    'nj_invesco_midcap',
    'nj_kotak_emerging',
    'nj_nippon_growth',
  };

  void _loadDefaultsForUser(String user) {
    final defaults = _defaults[user] ?? const <String, double>{};
    for (final c in _controllers.values) {
      c.clear();
    }
    for (final e in defaults.entries) {
      if (_controllers.containsKey(e.key)) {
        _controllers[e.key]!.text =
            e.value == 0 ? '0' : e.value.toStringAsFixed(0);
      }
    }
    setState(() {});
  }

  void _applyEditData(Map<String, dynamic> row) {
    _isEdit = true;
    final userArg = (row['user'] ?? row['user_select'] ?? '').toString();
    if (userArg == 'Kalyan' || userArg == 'Layan') _user = userArg;
    _month = (row['month'] ?? _month).toString();
    _year = (row['year'] ?? _year).toString();
    _loadDefaultsForUser(_user);
    for (final entry in row.entries) {
      final key = _editMapping[entry.key] ?? entry.key;
      final ctrl = _controllers[key];
      if (ctrl == null) {
        continue;
      }
      final n = double.tryParse('${entry.value}');
      if (n != null) {
        ctrl.text = n.toStringAsFixed(0);
      }
    }
  }

  double _parse(String value) =>
      double.tryParse(value.replaceAll(',', '')) ?? 0;
  String _fmt(double value) => NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹ ',
    decimalDigits: 2,
  ).format(value);

  List<_FieldItem> get _activeFields =>
      _sections[_user]!.expand((s) => s.fields).toList();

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
      'user_select': _user,
    };
    for (final f in _activeFields) {
      body[f.key] = _parse(_controllers[f.key]!.text);
    }
    try {
      await _service.saveData(body);
      if (mounted) {
        _showToast('Investment details saved for $_month $_year ($_user).');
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
    final sections = _sections[_user]!;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          'MSI Entry',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'MSI Reports',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => Navigator.pushNamed(context, '/report/msi'),
          ),
          IconButton(
            tooltip: 'Home',
            icon: const Icon(Icons.home_outlined),
            onPressed: () => Navigator.pushNamed(context, '/'),
          ),
        ],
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
                            JournalMasthead(
                              title:
                                  _isEdit
                                      ? 'Edit journal entry'
                                      : 'New journal entry',
                              description:
                                  'Record monthly contributions by platform.',
                              user: _user,
                              onUser: (user) {
                                if (user == _user) return;
                                FocusScope.of(context).unfocus();
                                _user = user;
                                _loadDefaultsForUser(user);
                              },
                            ),
                            const SizedBox(height: 24),
                            const JournalKicker('Contribution period'),
                            const SizedBox(height: 10),
                            LayoutBuilder(
                              builder: (_, bounds) {
                                final month = _periodPicker(
                                  'Month',
                                  _month,
                                  ktMonths,
                                  (value) => setState(() => _month = value),
                                );
                                final year = _periodPicker(
                                  'Year',
                                  _year,
                                  _years,
                                  (value) => setState(() => _year = value),
                                );
                                if (bounds.maxWidth <
                                    MediaQuery.textScalerOf(
                                      context,
                                    ).scale(220)) {
                                  return Column(
                                    children: [
                                      month,
                                      const SizedBox(height: 12),
                                      year,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Flexible(child: month),
                                    const SizedBox(width: 12),
                                    Flexible(child: year),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 28),
                            const JournalKicker('Platform ledger'),
                            const SizedBox(height: 4),
                            const JournalHeading('Contributions'),
                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            for (final section in sections)
                              _buildSection(
                                section,
                                initiallyExpanded: section == sections.first,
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

  Widget _periodPicker(
    String label,
    String selected,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      key: ValueKey(label),
      value: selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final option in {...options, selected})
          DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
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
          key: ValueKey('$_user/${section.title}'),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: CircleAvatar(
            backgroundColor: scheme.secondaryContainer,
            foregroundColor: scheme.onSecondaryContainer,
            child: Icon(section.icon, size: 20),
          ),
          title: Text(section.title, style: theme.textTheme.titleMedium),
          subtitle: Text(
            '${section.fields.length} investments · ${_fmt(subtotal)}',
          ),
          childrenPadding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
          children: [
            LayoutBuilder(
              builder: (_, bounds) {
                final twoColumns =
                    bounds.maxWidth >=
                    MediaQuery.textScalerOf(context).scale(520);
                return Wrap(
                  spacing: 20,
                  runSpacing: 18,
                  children: [
                    for (final field in section.fields)
                      SizedBox(
                        width:
                            twoColumns
                                ? (bounds.maxWidth - 20) / 2
                                : bounds.maxWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ExcludeSemantics(
                              child: Text(
                                field.label,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Semantics(
                              label: field.label,
                              child: TextField(
                                key: ValueKey(field.key),
                                controller: _controllers[field.key],
                                readOnly: _loading,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: const TextStyle(
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                                decoration: InputDecoration(
                                  prefixText: '₹ ',
                                  hintText: '0',
                                  filled: true,
                                  fillColor: scheme.surfaceContainerLow,
                                  border: const OutlineInputBorder(),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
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
    return Material(
      color: scheme.primaryContainer,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly total',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _fmt(_total),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontFamily: 'Georgia',
                            fontFamilyFallback: const ['serif'],
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed:
                      _loading
                          ? null
                          : () {
                            FocusScope.of(context).unfocus();
                            _save();
                          },
                  child:
                      _loading
                          ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: 'Saving entry',
                            ),
                          )
                          : Text(_isEdit ? 'Update' : 'Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldSpec {
  const _FieldSpec({
    required this.title,
    required this.icon,
    required this.fields,
  });
  final String title;
  final IconData icon;
  final List<_FieldItem> fields;
}

class _FieldItem {
  const _FieldItem(this.key, this.label);
  final String key;
  final String label;
}
