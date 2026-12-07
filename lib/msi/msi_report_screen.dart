import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core_constants.dart';
import 'msi_journal_header.dart';
import 'msi_service.dart';

part 'msi_journal_widgets.dart';

class MsiReportScreen extends StatefulWidget {
  const MsiReportScreen({super.key, this.service});
  final MsiService? service;

  @override
  State<MsiReportScreen> createState() => _MsiReportScreenState();
}

class _MsiReportScreenState extends State<MsiReportScreen> {
  late final _service = widget.service ?? MsiService();
  Map<String, double> _xirrMap = {};

  static const _aliases = {
    'coin_quantum_liquid': [
      'coin_quantum_liquid',
      'quantum_liquid',
      'Quantum Liquid Debt Fund Max -10%',
    ],
    'coin_navi_nifty': [
      'coin_navi_nifty',
      'navi_nifty',
      'Navi Nifty 50 Index Funds',
    ],
    'coin_invesco_small': [
      'coin_invesco_small',
      'invesco_small',
      'Invesco India Small Cap Fund',
    ],
    'coin_axis_nifty': [
      'coin_axis_nifty',
      'axis_nifty',
      'Axis Nifty 100 Index Fund',
    ],
    'coin_birla_nifty': [
      'coin_birla_nifty',
      'birla_nifty',
      'Aditya Birla Sun Life Nifty 50 Index',
    ],
    'coin_dsp_nifty': [
      'coin_dsp_nifty',
      'dsp_nifty',
      'DSP Nifty 50 Index Fund',
    ],
    'coin_edelweiss_bond': [
      'coin_edelweiss_bond',
      'edelweiss_bond',
      'EdelWeiss Bharat Bond FOF - Apr 2031',
    ],
    'coin_canara_small': [
      'coin_canara_small',
      'canara_small',
      'Canara Robeco Small Cap Fund Direct',
    ],
    'coin_quant_small': [
      'coin_quant_small',
      'quant_small',
      'Quant Small Cap Fund Direct Plan[Lum-sum]',
    ],
    'coin_birla_psu': [
      'coin_birla_psu',
      'birla_psu',
      'Aditya Birla Sun Life PSU Equity Direct[Lum-sum]',
    ],
    'coin_power_grid': [
      'coin_power_grid',
      'power_grid',
      'Power Grid Corp(Stock)',
    ],
    'ppf_account': ['ppf_account', 'ppf', 'PPF'],
    'ssa_account': ['ssa_account', 'ssa', 'Sukanya Samriddhi Account (SSA)'],
    'nps_tier1': ['nps_tier1', 'NPS TIER1', 'NPS Tier - 1'],
    'nps_tier2': ['nps_tier2', 'NPS TIER2', 'NPS Tier - 2'],
    'nsc_account': ['nsc_account', 'nsc', 'National Savings Certificate (NSC)'],
    'ind_jio_flexi': ['ind_jio_flexi', 'JioBlackRock Flexi Cap Fund'],
    'ind_bandhan_small': ['ind_bandhan_small', 'Bandhan Small Cap Fund'],
    'ind_ntpc_green': ['ind_ntpc_green', 'NTPC Green Stock'],
    'nj_dsp_midcap': [
      'nj_dsp_midcap',
      'Dsp Midcap',
      'DSP India Midcap',
      'DSP Midcap Fund',
    ],
    'nj_axis_midcap': [
      'nj_axis_midcap',
      'Axis Midcap',
      'Axis India Midcap',
      'Axis Midcap Fund',
    ],
    'nj_invesco_midcap': [
      'nj_invesco_midcap',
      'Invesco Midcap',
      'Invesco India Midcap Fund',
      'Invesco',
    ],
    'nj_kotak_emerging': [
      'nj_kotak_emerging',
      'Kotak Emerging',
      'Kotak Emerging Equity',
      'Kotak',
    ],
    'nj_nippon_growth': [
      'nj_nippon_growth',
      'Nippon Growth',
      'Nippon India Growth Fund',
      'Nippon',
    ],
  };

  static const _platformsKalyan = {
    'coin': _Platform('Zerodha Coin', Icons.currency_rupee, 0, [
      'coin_quantum_liquid',
      'coin_navi_nifty',
      'coin_invesco_small',
      'coin_axis_nifty',
      'coin_birla_nifty',
      'coin_dsp_nifty',
      'coin_edelweiss_bond',
    ]),
    'groww': _Platform('Groww', Icons.eco, 90, [
      'coin_canara_small',
      'coin_quant_small',
      'coin_birla_psu',
      'coin_power_grid',
    ]),
    'govt': _Platform('Govt. Schemes', Icons.account_balance, 180, [
      'ppf_account',
      'ssa_account',
      'nps_tier1',
      'nps_tier2',
      'nsc_account',
    ]),
    'nj': _Platform('NJ Wealth', Icons.work, 270, [
      'nj_dsp_midcap',
      'nj_axis_midcap',
      'nj_invesco_midcap',
      'nj_kotak_emerging',
      'nj_nippon_growth',
    ]),
  };

  static const _platformsLatha = {
    'indmoney': _Platform('INDMoney', Icons.show_chart, 45, [
      'ind_jio_flexi',
      'ind_bandhan_small',
      'ind_ntpc_green',
    ]),
  };

  bool _loading = true;
  bool _loadFailed = false;
  bool _showTotal = false;
  int _tab = 0; // 0=This Month, 1=All Time, 2=Transaction History
  int _monthIndex = -1;
  String? _historyYear;
  String? _historyFy;
  String _historyMode = 'Year'; // 'Year' or 'FY'
  List<Map<String, dynamic>> _rows = [];

  Map<String, _Platform> get _activePlatforms =>
      {..._platformsKalyan, ..._platformsLatha};

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  String _currency(num amount, {bool symbol = true, bool compact = false}) {
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: symbol ? 'Rs. ' : '',
      decimalDigits: 0,
    );
    return compact
        ? NumberFormat('#,##0', 'en_IN').format(amount)
        : fmt.format(amount);
  }

  double _num(Object? v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    final s = v.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(s) ?? 0;
  }

  String _label(String key) {
    const labels = {
      'coin_quantum_liquid': 'Quantum Liquid',
      'coin_navi_nifty': 'Navi Nifty 50',
      'coin_invesco_small': 'Invesco Small Cap',
      'coin_axis_nifty': 'Axis Nifty 50',
      'coin_birla_nifty': 'Birla Nifty 50',
      'coin_dsp_nifty': 'DSP Nifty 50',
      'coin_edelweiss_bond': 'Edelweiss Bond',
      'coin_canara_small': 'Canara Small',
      'coin_quant_small': 'Quant Small',
      'coin_birla_psu': 'Birla Psu',
      'coin_power_grid': 'Power Grid',
      'ppf_account': 'PPF',
      'ssa_account': 'SSA',
      'nps_tier1': 'NPS TIER1',
      'nps_tier2': 'NPS TIER2',
      'nsc_account': 'NSC',
      'ind_jio_flexi': 'Jio Flexi',
      'ind_bandhan_small': 'Bandhan Small',
      'ind_ntpc_green': 'NTPC Green',
      'nj_dsp_midcap': 'Dsp Midcap',
      'nj_axis_midcap': 'Axis Midcap',
      'nj_invesco_midcap': 'Invesco Midcap',
      'nj_kotak_emerging': 'Kotak Emerging',
      'nj_nippon_growth': 'Nippon Growth',
    };
    if (labels.containsKey(key)) return labels[key]!;
    String s =
        key
            .replaceAll('coin_', '')
            .replaceAll('ind_', '')
            .replaceAll('_', ' ')
            .trim();
    if (s.isEmpty) return key;
    return s
        .split(' ')
        .map((w) => w.isEmpty ? '' : "${w[0].toUpperCase()}${w.substring(1)}")
        .join(' ');
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _service.fetchReport(),
        _service.fetchXirr().catchError((_) => {'data': []}),
      ]);
      final data = results[0];
      final xirrData = results[1];

      final List<dynamic> xList =
          (xirrData is Map ? xirrData['data'] : xirrData) ?? [];
      final map = <String, double>{};
      for (final e in xList) {
        if (e is Map) {
          final k = e['key']?.toString() ?? '';
          final x = double.tryParse(e['xirr']?.toString() ?? '') ?? 0.0;
          if (k.isNotEmpty) map[k] = x;
        }
      }
      _xirrMap = map;

      List<dynamic> list = [];
      if (data is Map) {
        list =
            data['data'] ??
            data['records'] ??
            data['result'] ??
            data['rows'] ??
            [];
      } else if (data is List) {
        list = data;
      }

      final normalizedRows =
          list
              .whereType<Map>()
              .map((e) => _normalize(Map<String, dynamic>.from(e)))
              .map((e) {
                if (e['month'] == null || e['year'] == null) {
                  final now = DateTime.now();
                  e['month'] ??= ktMonths[now.month - 1];
                  e['year'] ??= now.year.toString();
                }
                return e;
              })
              .toList();

      final allPlatforms = {..._platformsKalyan, ..._platformsLatha};
      final allKnownFields =
          allPlatforms.values.expand((p) => p.fields).toSet();

      final mergedMap = <String, Map<String, dynamic>>{};
      for (final r in normalizedRows) {
        final key =
            "${r['month']}_${r['year']}"
                .toLowerCase()
                .trim();
        if (mergedMap.containsKey(key)) {
          final existing = mergedMap[key]!;
          for (final f in r.keys) {
            if (f == 'month' ||
                f == 'year' ||
                f == 'user_select' ||
                f == 'user' ||
                f == 'total_investment') {
              continue;
            }
            final val = _num(r[f]);
            if (val > 0) existing[f] = (existing[f] ?? 0) + val;
          }
        } else {
          mergedMap[key] = Map<String, dynamic>.from(r);
        }
      }

      for (final r in mergedMap.values) {
        double total = 0;
        for (final f in allKnownFields) {
          total += _num(r[f]);
        }
        r['total_investment'] = total;
      }

      final finalRows = mergedMap.values.toList();
      finalRows.sort((a, b) {
        final ay = _toInt(a['year']), by = _toInt(b['year']);
        if (ay != by) return ay.compareTo(by);
        return ktMonths
            .indexOf(a['month'].toString())
            .compareTo(ktMonths.indexOf(b['month'].toString()));
      });

      if (!mounted) return;
      setState(() {
        _loadFailed = false;
        _rows = finalRows;
        _updateMonthIndex();
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadFailed = true);
        if (_userRows().isNotEmpty) {
          _showToast(
            'Refresh failed. Showing the last loaded entries: $e',
            isError: true,
          );
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _updateMonthIndex() {
    final userRows = _userRows();
    if (userRows.isEmpty) {
      _monthIndex = -1;
      return;
    }
    final now = DateTime.now();
    final m = ktMonths[now.month - 1], y = '${now.year}';
    final idx = userRows.indexWhere(
      (r) => r['month'] == m && '${r['year']}' == y,
    );
    final targetRow = idx == -1 ? userRows.last : userRows[idx];
    _monthIndex = _rows.indexOf(targetRow);
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    final foreground =
        isError ? scheme.onErrorContainer : scheme.onInverseSurface;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: foreground,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        backgroundColor:
            isError ? scheme.errorContainer : scheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  int _toInt(Object? v) => int.tryParse('${v ?? 0}') ?? 0;

  Map<String, dynamic> _normalize(Map<String, dynamic> row) {
    final keys = row.keys.toList();
    dynamic find(String field) {
      final aliases = _aliases[field] ?? [field];
      for (final a in aliases) {
        if (row.containsKey(a)) return row[a];
        final lowA = a.toLowerCase().trim();
        final exact = keys.firstWhere(
          (k) => k.toLowerCase().trim() == lowA,
          orElse: () => '',
        );
        if (exact.isNotEmpty) return row[exact];
        final fuzzyKey = keys.firstWhere((k) {
          final normK = k.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
          final normA = lowA.replaceAll(RegExp(r'[^a-z0-9]'), '');
          return (normK.isNotEmpty && normA.isNotEmpty) &&
              (normK.contains(normA) || normA.contains(normK));
        }, orElse: () => '');
        if (fuzzyKey.isNotEmpty) return row[fuzzyKey];
      }
      return null;
    }

    String? normMonth(dynamic m) {
      if (m == null) return null;
      if (m is int && m >= 1 && m <= 12) return ktMonths[m - 1];
      final parsedInt = int.tryParse(m.toString().trim());
      if (parsedInt != null && parsedInt >= 1 && parsedInt <= 12) {
        return ktMonths[parsedInt - 1];
      }
      final s = m.toString().toLowerCase().trim();
      for (final km in ktMonths) {
        if (s.contains(km.toLowerCase())) {
          return km;
        }
      }
      final lettersOnly = s.replaceAll(RegExp(r'[^a-z]'), '');
      if (lettersOnly.length >= 3) {
        final prefix = lettersOnly.substring(0, 3);
        for (final km in ktMonths) {
          if (km.toLowerCase().startsWith(prefix)) {
            return km;
          }
        }
      }
      final dt = DateTime.tryParse(m.toString());
      if (dt != null) {
        return ktMonths[dt.month - 1];
      }
      return null;
    }

    String? normYear(dynamic y) {
      if (y == null) return null;
      if (y is int && y >= 2000 && y <= 2100) return y.toString();
      final match = RegExp(r'\b(20\d{2})\b').firstMatch(y.toString().trim());
      if (match != null) return match.group(1);
      final match2 = RegExp(r'\b(19\d{2})\b').firstMatch(y.toString().trim());
      if (match2 != null) return match2.group(1);
      final dt = DateTime.tryParse(y.toString());
      if (dt != null) {
        return dt.year.toString();
      }
      return null;
    }

    var rawMonth =
        find('month') ??
        find('Month') ??
        find('MONTH') ??
        find('Period') ??
        find('PERIOD');
    var rawYear =
        find('year') ??
        find('Year') ??
        find('YEAR') ??
        find('Period') ??
        find('PERIOD');

    if (rawMonth == null || rawYear == null) {
      final ts = find('timestamp') ?? find('Timestamp') ?? find('savedAt') ?? find('date') ?? find('Date');
      if (ts != null) {
        final dt = DateTime.tryParse(ts.toString());
        if (dt != null) {
          rawMonth ??= dt.month;
          rawYear ??= dt.year;
        }
      }
    }

    final out = <String, dynamic>{
      'month': normMonth(rawMonth),
      'year': normYear(rawYear),
      'user_select':
          (find('user_select') ??
                  find('user') ??
                  find('User') ??
                  find('USER') ??
                  'Kalyan')
              .toString()
              .trim(),
    };
    final allPlatforms = {..._platformsKalyan, ..._platformsLatha};
    for (final p in allPlatforms.values) {
      for (final f in p.fields) {
        out[f] = _num(find(f));
      }
    }
    return out;
  }

  List<Map<String, dynamic>> _userRows() => _rows;

  double _rowTotal(Map<String, dynamic> row, {String? category}) {
    if (category == null) return _num(row['total_investment']);
    final platform = _activePlatforms[category];
    return platform == null
        ? 0
        : platform.fields.fold<double>(0, (s, f) => s + _num(row[f]));
  }

  Future<void> _editMonth(Map<String, dynamic> row) async {
    await Navigator.pushNamed(
      context,
      '/msi',
      arguments: {...row},
    );
    if (mounted) _fetch();
  }

  List<Map<String, dynamic>> _historyRows() {
    final filtered = _userRows();
    final rows = _historyAsc ? [...filtered] : filtered.reversed.toList();
    return rows;
  }

  bool get _historyAsc => false;

  Future<void> _addEntry() async {
    await Navigator.pushNamed(context, '/msi');
    if (mounted) await _fetch();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder:
          (journalContext, pageConstraints) => Scaffold(
            appBar: AppBar(
              centerTitle: false,
              automaticallyImplyLeading: false,
              titleSpacing: 16,
              title: const Text(
                'MSI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              actions: [
                IconButton(
                  tooltip: 'Configure XIRR %',
                  onPressed:
                      () => Navigator.pushNamed(
                        context,
                        '/report/msi/xirr',
                      ).then((_) => _fetch()),
                  icon: const Icon(Icons.analytics_rounded),
                ),
                IconButton(
                  tooltip: 'Refresh report',
                  onPressed: _loading ? null : _fetch,
                  icon: const Icon(Icons.refresh),
                ),
                IconButton(
                  tooltip: 'Add investment',
                  onPressed: _addEntry,
                  icon: const Icon(Icons.add),
                ),
                IconButton(
                  tooltip: 'Appearance settings',
                  onPressed: () => Navigator.pushNamed(context, '/settings'),
                  icon: const Icon(Icons.settings),
                ),
                IconButton(
                  tooltip: 'Home',
                  onPressed: () => Navigator.pushNamed(context, '/'),
                  icon: const Icon(Icons.home_filled),
                ),
                const SizedBox(width: 2),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  color:
                      Theme.of(context).brightness == Brightness.dark
                          ? ktBorderWhite10
                          : Colors.black.withValues(alpha: 0.08),
                ),
              ),
            ),
            body: SafeArea(
              top: false,
              child:
                  _loading
                      ? const Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Loading journal',
                        ),
                      )
                      : _journal(journalContext),
            ),
          ),
    );
  }

  Widget _journal(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = _userRows();
    final month = _monthIndex < 0 ? null : _rows[_monthIndex];
    final index = month == null ? -1 : rows.indexOf(month);
    final total = rows.fold<double>(0, (sum, r) => sum + _rowTotal(r));
    final allTime = <String, double>{};
    double government = 0, other = 0;
    for (final entry in _activePlatforms.entries) {
      for (final field in entry.value.fields) {
        final amount = rows.fold<double>(0, (sum, r) => sum + _num(r[field]));
        allTime[field] = amount;
        if (entry.key == 'govt') {
          government += amount;
        } else {
          other += amount;
        }
      }
    }



    double allTimeProjectedMf = 0;
    double mfXirr = _xirrMap['mutual_funds'] ?? 12.0;

    final stockKeys = {'coin_power_grid', 'ind_ntpc_green'};
    final govtKeys = {
      'ppf_account',
      'ssa_account',
      'nps_tier1',
      'nps_tier2',
      'nsc_account',
    };
    final indMfKeys = {'ind_jio_flexi', 'ind_bandhan_small'};
    double indMfInv = 0;
    double indMfProj = 0;
    double indMfRate = _xirrMap['indmoney_mf'] ?? mfXirr;

    final stockInvMap = <String, double>{
      'coin_power_grid': 0,
      'ind_ntpc_green': 0,
    };
    final stockProjMap = <String, double>{
      'coin_power_grid': 0,
      'ind_ntpc_green': 0,
    };

    final govtInvMap = <String, double>{
      'ppf_account': 0,
      'ssa_account': 0,
      'nps_tier1': 0,
      'nps_tier2': 0,
      'nsc_account': 0,
    };
    final govtProjMap = <String, double>{
      'ppf_account': 0,
      'ssa_account': 0,
      'nps_tier1': 0,
      'nps_tier2': 0,
      'nsc_account': 0,
    };

    double otherMfInv = 0;
    double otherMfProj = 0;

    final now = DateTime.now();
    final allPlatforms = {..._platformsKalyan, ..._platformsLatha};
    final allKnownFields = allPlatforms.values.expand((p) => p.fields).toSet();

    for (final r in rows) {
      final mStr = r['month']?.toString() ?? 'Jan';
      final yStr = r['year']?.toString() ?? '${now.year}';
      final mIdx = ktMonths.indexOf(mStr);
      final yearInt = int.tryParse(yStr) ?? now.year;
      final monthInt = mIdx >= 0 ? mIdx + 1 : 1;

      final contribDate = DateTime(yearInt, monthInt, 15);
      final daysDiff = now.difference(contribDate).inDays;
      final yearsElapsed = daysDiff > 0 ? daysDiff / 365.25 : 0.0;

      for (final entry in allKnownFields) {
        final amt = _num(r[entry]);
        if (amt <= 0) continue;

        if (stockKeys.contains(entry)) {
          final rate = _xirrMap[entry] ?? _xirrMap['stocks'] ?? 12.0;
          stockInvMap[entry] = (stockInvMap[entry] ?? 0) + amt;
          stockProjMap[entry] =
              (stockProjMap[entry] ?? 0) +
              amt * math.pow(1 + rate / 100, yearsElapsed);
        } else if (govtKeys.contains(entry)) {
          final defaultRate =
              entry.contains('ppf')
                  ? 7.1
                  : entry.contains('nsc')
                      ? 7.7
                      : entry.contains('ssa')
                          ? 8.2
                          : 10.0;
          final rate =
              _xirrMap[entry] ?? _xirrMap['govt_schemes'] ?? defaultRate;
          govtInvMap[entry] = (govtInvMap[entry] ?? 0) + amt;
          govtProjMap[entry] =
              (govtProjMap[entry] ?? 0) +
              amt * math.pow(1 + rate / 100, yearsElapsed);
        } else if (indMfKeys.contains(entry)) {
          indMfInv += amt;
          final projAmt = amt * math.pow(1 + indMfRate / 100, yearsElapsed);
          indMfProj += projAmt;
          allTimeProjectedMf += projAmt;
        } else {
          otherMfInv += amt;
          final projAmt = amt * math.pow(1 + mfXirr / 100, yearsElapsed);
          otherMfProj += projAmt;
          allTimeProjectedMf += projAmt;
        }
      }
    }

    final stockItems = <_ItemEstimate>[];
    double stockTotalInv = 0, stockTotalProj = 0;
    for (final key in stockKeys) {
      final inv = stockInvMap[key] ?? 0;
      final proj = stockProjMap[key] ?? 0;
      final rate = _xirrMap[key] ?? _xirrMap['stocks'] ?? 12.0;
      final name =
          key == 'coin_power_grid' ? 'Power Grid Corp' : 'NTPC Green Stock';
      stockItems.add(_ItemEstimate(name, inv, proj, rate));
      stockTotalInv += inv;
      stockTotalProj += proj;
    }

    final govtItems = <_ItemEstimate>[];
    double govtTotalInv = 0, govtTotalProj = 0;
    for (final key in govtKeys) {
      final inv = govtInvMap[key] ?? 0;
      final proj = govtProjMap[key] ?? 0;
      final defaultRate =
          key.contains('ppf')
              ? 7.1
              : key.contains('nsc')
                  ? 7.7
                  : key.contains('ssa')
                      ? 8.2
                      : 10.0;
      final rate = _xirrMap[key] ?? _xirrMap['govt_schemes'] ?? defaultRate;
      String name = 'Govt Scheme';
      if (key == 'ppf_account') {
        name = 'PPF';
      } else if (key == 'ssa_account') {
        name = 'SSA';
      } else if (key == 'nps_tier1') {
        name = 'NPS Tier - 1';
      } else if (key == 'nps_tier2') {
        name = 'NPS Tier - 2';
      } else if (key == 'nsc_account') {
        name = 'NSC';
      }
      govtItems.add(_ItemEstimate(name, inv, proj, rate));
      govtTotalInv += inv;
      govtTotalProj += proj;
    }

    final mfItems = <_ItemEstimate>[
      _ItemEstimate('All Mutual Funds', otherMfInv, otherMfProj, mfXirr),
      _ItemEstimate('INDMoney Mutual Funds', indMfInv, indMfProj, indMfRate),
    ];
    final mfTotalInvested = otherMfInv + indMfInv;

    final allTimeProjectedTotal =
        allTimeProjectedMf + stockTotalProj + govtTotalProj;

    final summary = _JournalMargin(
      totalAmount: total,
      projectedTotalAmount: allTimeProjectedTotal,
      currency: (amount) => _currency(amount),
      market: _showTotal ? _currency(other) : '••••',
      government: _showTotal ? _currency(government) : '••••',
      marketProjected:
          _showTotal
              ? _currency(allTimeProjectedMf + stockTotalProj)
              : '••••',
      governmentProjected:
          _showTotal
              ? _currency(govtTotalProj)
              : '••••',
      visible: _showTotal,
      onToggle: () => setState(() => _showTotal = !_showTotal),
      onViewMore:
          () => _showProjectedDetailsDialog(
            context,
            mfTotalInvested,
            allTimeProjectedMf,
            mfXirr,
            mfItems,
            stockItems,
            stockTotalInv,
            stockTotalProj,
            govtItems,
            govtTotalInv,
            govtTotalProj,
            allTimeProjectedTotal,
          ),
      range:
          rows.isEmpty
              ? null
              : rows.length == 1
              ? _period(rows.first)
              : '${_period(rows.first)} – ${_period(rows.last)}',
    );
    final contentKey =
        _loadFailed && rows.isEmpty
            ? 'error/consolidated'
            : rows.isEmpty
            ? 'empty/consolidated'
            : 'consolidated/$_tab/${_tab == 0 ? _period(month!) : _historyYear ?? "all"}';
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final motionDuration =
        disableAnimations ? Duration.zero : const Duration(milliseconds: 320);
    final content =
        _loadFailed && rows.isEmpty
            ? _JournalNotice(
              title: 'Journal unavailable',
              message: 'The report could not be loaded.',
              action: 'Try again',
              onPressed: _fetch,
            )
            : rows.isEmpty
            ? _JournalNotice(
              title: 'No entries yet',
              message: 'There are no recorded contributions.',
              action: 'Add investment',
              onPressed: _addEntry,
            )
            : _tab == 2
            ? _historyIndex(context)
            : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JournalKicker(
                  _tab == 0 ? 'Monthly statement' : 'Cumulative statement',
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    JournalHeading(
                      _tab == 0 ? _period(month!) : 'All contributions',
                    ),
                    if (_tab == 0)
                      Wrap(
                        spacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          IconButton.outlined(
                            tooltip: 'Previous month',
                            onPressed:
                                index <= 0
                                    ? null
                                    : () => setState(
                                      () =>
                                          _monthIndex = _rows.indexOf(
                                            rows[index - 1],
                                          ),
                                    ),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          if (rows.length > 1)
                            PopupMenuButton<int>(
                              tooltip: 'Choose month',
                              onSelected:
                                  (rowIndex) =>
                                      setState(() => _monthIndex = rowIndex),
                              itemBuilder:
                                  (_) => [
                                    for (final row in rows)
                                      PopupMenuItem<int>(
                                        value: _rows.indexOf(row),
                                        child: Text(_period(row)),
                                      ),
                                  ],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.calendar_month_outlined,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          IconButton.outlined(
                            tooltip: 'Next month',
                            onPressed:
                                index < 0 || index == rows.length - 1
                                    ? null
                                    : () => setState(
                                      () =>
                                          _monthIndex = _rows.indexOf(
                                            rows[index + 1],
                                          ),
                                    ),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_tab == 0)
                  _AmountLine(
                    'Contributed this month',
                    _currency(_rowTotal(month!)),
                  )
                else
                  Text(
                    'Across ${rows.length} recorded ${rows.length == 1 ? "month" : "months"}',
                  ),
                const SizedBox(height: 16),
                _ContributionMix(
                  values: [
                    for (final entry in _activePlatforms.entries)
                      MapEntry(
                        entry.value.name,
                        _rowTotal(
                          _tab == 0 ? month! : allTime,
                          category: entry.key,
                        ),
                      ),
                  ],
                  colors: [
                    for (final entry in _activePlatforms.entries)
                      entry.value.tint(scheme),
                  ],
                  currency: _currency,
                ),
                const SizedBox(height: 24),
                const JournalKicker('Platform ledger'),
                const Divider(),
                for (final entry in _activePlatforms.entries)
                  _platformLine(
                    entry.key,
                    _tab == 0 ? month! : allTime,
                    scheme,
                  ),
              ],
            );
    final animatedContent =
        disableAnimations
            ? content
            : AnimatedSize(
              duration: motionDuration,
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: motionDuration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder:
                    (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, .035),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                child: KeyedSubtree(key: ValueKey(contentKey), child: content),
              ),
            );
    final statement = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DefaultTabController(
          length: 3,
          initialIndex: _tab,
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            onTap: (i) => setState(() => _tab = i),
            tabs: const [
              Tab(text: 'Month'),
              Tab(text: 'All Time'),
              Tab(text: 'History'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        animatedContent,
      ],
    );

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width < 600 ? 16 : 32,
              16,
              MediaQuery.sizeOf(context).width < 600 ? 16 : 32,
              40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration:
                      MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder:
                      (context, progress, child) => Opacity(
                        opacity: progress,
                        child: Transform.translate(
                          offset: Offset(0, (1 - progress) * 10),
                          child: child,
                        ),
                      ),
                ),
                LayoutBuilder(
                  builder: (_, constraints) {
                    if (rows.isEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          summary,
                          const SizedBox(height: 20),
                          statement,
                        ],
                      );
                    }

                    if (constraints.maxWidth >= 810 &&
                        MediaQuery.textScalerOf(context).scale(16) <= 22) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: statement),
                          const SizedBox(width: 40),
                          SizedBox(width: 280, child: summary),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        summary,
                        const SizedBox(height: 20),
                        statement,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _period(Map<String, dynamic> row) => "${row['month']} ${row['year']}";

  Widget _platformLine(
    String key,
    Map<String, dynamic> data,
    ColorScheme scheme,
  ) {
    final platform = _activePlatforms[key]!;
    final tint = platform.tint(scheme);
    final total = _rowTotal(data, category: key);
    return _PlatformLine(
      key: PageStorageKey('consolidated/$key'),
      platform: platform,
      tint: tint,
      total: _currency(total),
      funds: [
        for (final field in platform.fields)
          _FundAmountLine(
            _label(field),
            _num(data[field]),
            total,
            tint,
            _currency,
            onTap:
                _tab == 1
                    ? () => _showFundTransactions(field, _label(field))
                    : null,
          ),
      ],
    );
  }

  void _showFundTransactions(String field, String fundName) {
    final txs = <Map<String, dynamic>>[];
    double totalInvested = 0;
    double totalProjected = 0;
    final rate = _xirrMap[field] ?? _xirrMap['mutual_funds'] ?? 12.0;
    final now = DateTime.now();

    for (final r in _rows) {
      final amt = _num(r[field]);
      if (amt > 0) {
        final mStr = r['month']?.toString() ?? 'Jan';
        final yStr = r['year']?.toString() ?? '${now.year}';
        final mIdx = ktMonths.indexOf(mStr);
        final yearInt = int.tryParse(yStr) ?? now.year;
        final monthInt = mIdx >= 0 ? mIdx + 1 : 1;

        final contribDate = DateTime(yearInt, monthInt, 15);
        final daysDiff = now.difference(contribDate).inDays;
        final yearsElapsed = daysDiff > 0 ? daysDiff / 365.25 : 0.0;
        final proj = amt * math.pow(1 + rate / 100, yearsElapsed);

        totalInvested += amt;
        totalProjected += proj;

        txs.add({
          'month': mStr,
          'year': yStr,
          'monthIndex': mIdx,
          'yearInt': yearInt,
          'amount': amt,
          'projected': proj,
        });
      }
    }

    txs.sort((a, b) {
      final ay = a['yearInt'] as int;
      final by = b['yearInt'] as int;
      if (ay != by) return ay.compareTo(by);
      return (a['monthIndex'] as int).compareTo(b['monthIndex'] as int);
    });

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor:
          Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF090D16)
              : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder:
          (sheetContext) => _FundTransactionsSheet(
            fundName: fundName,
            txs: txs,
            totalInvested: totalInvested,
            totalProjected: totalProjected,
            rate: rate,
            currency: _currency,
            getFy: _getFyForTx,
          ),
    );
  }

  String _getFyForTx(Map<String, dynamic> tx) {
    final m = tx['month']?.toString() ?? 'Jan';
    final y = _toInt(tx['year']);
    final mIdx = ktMonths.indexOf(m);
    int startYear = (mIdx >= 3) ? y : y - 1;
    int endYear = startYear + 1;
    return 'FY $startYear-${endYear % 100}';
  }

  String _getFy(Map<String, dynamic> row) {
    final m = row['month']?.toString() ?? 'Jan';
    final y = _toInt(row['year']);
    final mIdx = ktMonths.indexOf(m);
    int startYear = (mIdx >= 3) ? y : y - 1;
    int endYear = startYear + 1;
    return 'FY $startYear-${endYear % 100}';
  }

  int _fyMonthOrder(String month) {
    final idx = ktMonths.indexOf(month);
    return (idx >= 3) ? (idx - 3) : (idx + 9);
  }

  Widget _historyIndex(BuildContext context) {
    final allUserRows = _userRows();
    final years =
        allUserRows.map((row) => '${row['year']}').toSet().toList()
          ..sort((a, b) => _toInt(b).compareTo(_toInt(a)));

    final fys = allUserRows.map(_getFy).toSet().toList()
      ..sort((a, b) {
        int getStart(String fy) => int.tryParse(fy.replaceAll(RegExp(r'[^0-9]'), '').substring(0, 4)) ?? 0;
        return getStart(b).compareTo(getStart(a));
      });

    List<Map<String, dynamic>> visibleRows;
    if (_historyMode == 'Year') {
      final yearRows = _historyAsc ? [...allUserRows] : allUserRows.reversed.toList();
      visibleRows =
          _historyYear == null
              ? yearRows
              : yearRows.where((row) => '${row['year']}' == _historyYear).toList();
    } else {
      final sortedFyRows = [...allUserRows];
      sortedFyRows.sort((a, b) {
        final fyA = _getFy(a), fyB = _getFy(b);
        if (fyA != fyB) {
          int getStart(String fy) => int.tryParse(fy.replaceAll(RegExp(r'[^0-9]'), '').substring(0, 4)) ?? 0;
          return getStart(fyB).compareTo(getStart(fyA));
        }
        return _fyMonthOrder(a['month'].toString()).compareTo(_fyMonthOrder(b['month'].toString()));
      });
      visibleRows =
          _historyFy == null
              ? sortedFyRows
              : sortedFyRows.where((row) => _getFy(row) == _historyFy).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: JournalKicker('Archive view')),
            Text(
              '${visibleRows.length} ${visibleRows.length == 1 ? "entry" : "entries"}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const JournalHeading('Entry archive'),
            TextButton.icon(
              icon: const Icon(Icons.table_chart_outlined),
              label: const Text('Compare entries'),
              onPressed: () => _compare(context, visibleRows),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Two chips on top for Year & FY
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('Year'),
              selected: _historyMode == 'Year',
              onSelected: (selected) {
                if (selected) setState(() => _historyMode = 'Year');
              },
            ),
            ChoiceChip(
              label: const Text('FY (Apr-Mar)'),
              selected: _historyMode == 'FY',
              onSelected: (selected) {
                if (selected) setState(() => _historyMode = 'FY');
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (_historyMode == 'Year') ...[
              ChoiceChip(
                label: const Text('All years'),
                selected: _historyYear == null,
                onSelected: (_) => setState(() => _historyYear = null),
              ),
              for (final year in years)
                ChoiceChip(
                  label: Text(year),
                  selected: _historyYear == year,
                  onSelected: (_) => setState(() => _historyYear = year),
                ),
            ] else ...[
              ChoiceChip(
                label: const Text('All FYs'),
                selected: _historyFy == null,
                onSelected: (_) => setState(() => _historyFy = null),
              ),
              for (final fy in fys)
                ChoiceChip(
                  label: Text(fy),
                  selected: _historyFy == fy,
                  onSelected: (_) => setState(() => _historyFy = fy),
                ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL INVESTED (${_historyMode == 'Year' ? (_historyYear != null ? 'Year $_historyYear' : 'All Years') : (_historyFy != null ? _historyFy! : 'All Financial Years')})',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${visibleRows.length} ${visibleRows.length == 1 ? "month" : "months"} recorded',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              Text(
                _currency(visibleRows.fold<double>(0, (sum, r) => sum + _rowTotal(r))),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (visibleRows.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Text('No entries found.'),
          ),
        for (int i = 0; i < visibleRows.length; i++) ...[
          if (_historyMode == 'Year') ...[
            if (i == 0 || visibleRows[i]['year'] != visibleRows[i - 1]['year'])
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: JournalKicker('${visibleRows[i]['year']}'),
              ),
          ] else ...[
            if (i == 0 || _getFy(visibleRows[i]) != _getFy(visibleRows[i - 1]))
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: JournalKicker(_getFy(visibleRows[i])),
              ),
          ],
          TweenAnimationBuilder<double>(
            key: ValueKey('consolidated/${_historyMode}/${_period(visibleRows[i])}'),
            tween: Tween(begin: 0, end: 1),
            duration:
                MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : Duration(
                      milliseconds: 260 + (i.clamp(0, 7) * 35).toInt(),
                    ),
            curve: Curves.easeOutCubic,
            builder:
                (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    offset: Offset(0, (1 - progress) * 8),
                    child: child,
                  ),
                ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.25),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                minLeadingWidth: 36,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.savings_outlined,
                    size: 17,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  _period(visibleRows[i]),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                subtitle: Text(
                  _historyMode == 'FY' ? _getFy(visibleRows[i]) : 'Contribution entry',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _currency(_rowTotal(visibleRows[i])),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
                onTap: () => _openEntry(context, visibleRows[i]),
              ),
            ),
          ),
        ],
        const Divider(height: 1),
      ],
    );
  }

  Future<void> _openEntry(
    BuildContext context,
    Map<String, dynamic> row,
  ) async {
    final edit = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder:
          (sheet) => SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JournalKicker('Consolidated / Journal entry'),
                  JournalHeading(_period(row)),
                  const SizedBox(height: 12),
                  _AmountLine('Total contributed', _currency(_rowTotal(row))),
                  for (final entry in _activePlatforms.entries)
                    if (_rowTotal(row, category: entry.key) > 0) ...[
                      const Divider(height: 32),
                      _AmountLine(
                        entry.value.name,
                        _currency(_rowTotal(row, category: entry.key)),
                        bold: true,
                      ),
                      for (final field in entry.value.fields)
                        if (_num(row[field]) > 0)
                          _AmountLine(
                            _label(field),
                            _currency(_num(row[field])),
                          ),
                    ],
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(sheet),
                        child: const Text('Close'),
                      ),
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(sheet, true),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit record'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
    if (edit == true && mounted) await _editMonth(row);
  }

  void _compare(BuildContext context, List<Map<String, dynamic>> rows) {
    showDialog<void>(
      context: context,
      builder:
          (dialog) => AlertDialog(
            title: const Text('Compare entries'),
            content: SizedBox(
              width: 920,
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      const DataColumn(label: Text('Period')),
                      const DataColumn(label: Text('Total'), numeric: true),
                      for (final platform in _activePlatforms.values)
                        for (final field in platform.fields)
                          DataColumn(
                            numeric: true,
                            label: Text('${platform.name}\n${_label(field)}'),
                          ),
                    ],
                    rows: [
                      for (final row in rows)
                        DataRow(
                          cells: [
                            DataCell(Text(_period(row))),
                            DataCell(Text(_currency(_rowTotal(row)))),
                            for (final platform in _activePlatforms.values)
                              for (final field in platform.fields)
                                DataCell(
                                  Text(
                                    _num(row[field]) == 0
                                        ? '—'
                                        : _currency(_num(row[field])),
                                  ),
                                ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showProjectedDetailsDialog(
    BuildContext context,
    double mfInv,
    double mfProj,
    double mfRate,
    List<_ItemEstimate> mfItems,
    List<_ItemEstimate> stockItems,
    double stockInv,
    double stockProj,
    List<_ItemEstimate> govtItems,
    double govtInv,
    double govtProj,
    double grandTotalProj,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final totalInv = mfInv + stockInv + govtInv;
    final totalGain = grandTotalProj - totalInv;
    final gainPct = totalInv > 0 ? (totalGain / totalInv) * 100 : 0.0;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor:
          isDark ? const Color(0xFF090D16) : const Color(0xFFF8FAFC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder:
          (sheetContext) => SafeArea(
            top: false,
            child: DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.6,
              maxChildSize: 0.95,
              expand: false,
              builder:
                  (context, scrollController) => ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    children: [
                      // Top Title & Settings
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: scheme.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.insights_rounded,
                              color: scheme.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PORTFOLIO VALUATION',
                                  style: TextStyle(
                                    color: scheme.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Projected Growth',
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black87,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              Navigator.pushNamed(
                                context,
                                '/report/msi/xirr',
                              ).then((_) => _fetch());
                            },
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  isDark
                                      ? Colors.white.withOpacity(0.06)
                                      : Colors.black.withOpacity(0.05),
                            ),
                            icon: Icon(
                              Icons.tune_rounded,
                              color: isDark ? Colors.white70 : Colors.black54,
                              size: 20,
                            ),
                            tooltip: 'Configure XIRR %',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Hero Grand Total Card with Glow / Gradient
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors:
                                isDark
                                    ? [
                                      const Color(0xFF1E1B4B),
                                      const Color(0xFF312E81),
                                    ]
                                    : [
                                      const Color(0xFFEEF2FF),
                                      const Color(0xFFE0E7FF),
                                    ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: scheme.primary.withOpacity(0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withOpacity(
                                isDark ? 0.2 : 0.1,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'TOTAL PROJECTED VALUATION',
                                  style: TextStyle(
                                    color:
                                        isDark
                                            ? const Color(0xFFA5B4FC)
                                            : const Color(0xFF4338CA),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ktEmerald.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.arrow_upward_rounded,
                                        color: ktEmerald,
                                        size: 13,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${gainPct >= 0 ? "+" : ""}${gainPct.toStringAsFixed(1)}%',
                                        style: const TextStyle(
                                          color: ktEmerald,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _currency(grandTotalProj.round()),
                              style: TextStyle(
                                color:
                                    isDark
                                        ? Colors.white
                                        : const Color(0xFF1E1B4B),
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Invested: ${_currency(totalInv.round())}',
                                  style: TextStyle(
                                    color:
                                        isDark
                                            ? Colors.white60
                                            : const Color(
                                              0xFF4338CA,
                                            ).withOpacity(0.8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Projected: ${_currency(totalGain.round())}',
                                  style: const TextStyle(
                                    color: ktEmerald,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Asset Allocation Bar
                      Builder(
                        builder: (_) {
                          final sumProj =
                              grandTotalProj > 0 ? grandTotalProj : 1.0;
                          final mfShare = mfProj / sumProj;
                          final stockShare = stockProj / sumProj;
                          final govtShare = govtProj / sumProj;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Asset Allocation Mix',
                                      style: TextStyle(
                                        color:
                                            isDark
                                                ? Colors.white60
                                                : Colors.black54,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'MF ${(mfShare * 100).toStringAsFixed(0)}% • Stk ${(stockShare * 100).toStringAsFixed(0)}% • Govt ${(govtShare * 100).toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        color:
                                            isDark
                                                ? Colors.white60
                                                : Colors.black54,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: SizedBox(
                                    height: 8,
                                    child: Row(
                                      children: [
                                        if (mfShare > 0)
                                          Expanded(
                                            flex:
                                                (mfShare * 100)
                                                    .round()
                                                    .clamp(1, 100),
                                            child: const ColoredBox(
                                              color: Color(0xFF06B6D4),
                                            ),
                                          ),
                                        if (stockShare > 0)
                                          Expanded(
                                            flex:
                                                (stockShare * 100)
                                                    .round()
                                                    .clamp(1, 100),
                                            child: const ColoredBox(
                                              color: Color(0xFFF59E0B),
                                            ),
                                          ),
                                        if (govtShare > 0)
                                          Expanded(
                                            flex:
                                                (govtShare * 100)
                                                    .round()
                                                    .clamp(1, 100),
                                            child: const ColoredBox(
                                              color: Color(0xFF10B981),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Mutual Funds Card
                      _buildCategoryCard(
                        title: 'Mutual Funds',
                        rateText: '${mfRate.toStringAsFixed(1)}% XIRR',
                        invested: mfInv,
                        projected: mfProj,
                        isDark: isDark,
                        scheme: scheme,
                        icon: Icons.currency_rupee,
                        items: [
                          for (final item in mfItems)
                            _MetricRow(
                              item.name,
                              item.invested,
                              item.projected,
                              item.rate,
                              isDark,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Stocks Card
                      _buildCategoryCard(
                        title: 'Stocks',
                        rateText: 'Individual XIRR',
                        invested: stockInv,
                        projected: stockProj,
                        isDark: isDark,
                        scheme: scheme,
                        icon: Icons.show_chart_rounded,
                        items: [
                          for (final item in stockItems)
                            _MetricRow(
                              item.name,
                              item.invested,
                              item.projected,
                              item.rate,
                              isDark,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Govt Schemes Card
                      _buildCategoryCard(
                        title: 'Government Schemes',
                        rateText: 'Scheme Returns',
                        invested: govtInv,
                        projected: govtProj,
                        isDark: isDark,
                        scheme: scheme,
                        icon: Icons.account_balance_rounded,
                        items: [
                          for (final item in govtItems)
                            _MetricRow(
                              item.name,
                              item.invested,
                              item.projected,
                              item.rate,
                              isDark,
                            ),
                        ],
                      ),
                    ],
                  ),
            ),
          ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required String rateText,
    required double invested,
    required double projected,
    required bool isDark,
    required ColorScheme scheme,
    required IconData icon,
    required List<Widget> items,
  }) {
    final gain = projected - invested;
    final pct = invested > 0 ? (gain / invested) * 100 : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              isDark
                  ? Colors.white.withOpacity(0.08)
                  : Colors.black.withOpacity(0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.secondary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: scheme.secondary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      rateText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _currency(projected.round()),
                    style: const TextStyle(
                      color: ktEmerald,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    '${pct >= 0 ? "+" : ""}${pct.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: pct >= 0 ? ktEmerald : Colors.redAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, thickness: 0.8),
          ),
          ...items,
        ],
      ),
    );
  }

  Widget _MetricRow(
    String name,
    double inv,
    double proj,
    double rate,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (rate != 0)
                  Text(
                    'Rate: ${rate >= 0 ? "+" : ""}${rate.toStringAsFixed(1)}%',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black45,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Invst: ${_currency(inv.round())}',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Gain: ${_currency(proj.round())}',
                style: const TextStyle(
                  color: ktEmerald,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FundTransactionsSheet extends StatefulWidget {
  const _FundTransactionsSheet({
    required this.fundName,
    required this.txs,
    required this.totalInvested,
    required this.totalProjected,
    required this.rate,
    required this.currency,
    required this.getFy,
  });

  final String fundName;
  final List<Map<String, dynamic>> txs;
  final double totalInvested;
  final double totalProjected;
  final double rate;
  final String Function(num, {bool symbol, bool compact}) currency;
  final String Function(Map<String, dynamic>) getFy;

  @override
  State<_FundTransactionsSheet> createState() => _FundTransactionsSheetState();
}

class _FundTransactionsSheetState extends State<_FundTransactionsSheet> {
  String _mode = 'Year'; // 'Year' or 'FY'

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final groups = <String, List<Map<String, dynamic>>>{};
    for (final tx in widget.txs) {
      final key = _mode == 'Year' ? tx['year'].toString() : widget.getFy(tx);
      groups.putIfAbsent(key, () => []).add(tx);
    }

    final sortedKeys = groups.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.fundName,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Date & Month-wise Transactions Ledger',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Invested',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.currency(widget.totalInvested),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: scheme.outlineVariant,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Projected (${widget.rate.toStringAsFixed(1)}%)',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: ktEmerald,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.currency(widget.totalProjected),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: ktEmerald,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Year-wise'),
                    selected: _mode == 'Year',
                    onSelected: (sel) {
                      if (sel) setState(() => _mode = 'Year');
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('FY-wise'),
                    selected: _mode == 'FY',
                    onSelected: (sel) {
                      if (sel) setState(() => _mode = 'FY');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child:
                    widget.txs.isEmpty
                        ? Center(
                          child: Text(
                            'N/A',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white60 : Colors.black45,
                            ),
                          ),
                        )
                        : ListView(
                          shrinkWrap: true,
                          children: [
                            for (final groupKey in sortedKeys) ...[
                              ..._buildGroupSection(
                                groupKey,
                                groups[groupKey]!,
                                isDark,
                                scheme,
                              ),
                              const SizedBox(height: 16),
                            ],
                          ],
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildGroupSection(
    String groupKey,
    List<Map<String, dynamic>> groupTxs,
    bool isDark,
    ColorScheme scheme,
  ) {
    final groupTotal = groupTxs.fold<double>(
      0,
      (s, t) => s + (t['amount'] as double),
    );
    final monthCount =
        groupTxs.map((tx) => '${tx['year']}-${tx['month']}').toSet().length;

    final pairs = <List<Map<String, dynamic>>>[];
    for (int i = 0; i < groupTxs.length; i += 2) {
      final chunk = <Map<String, dynamic>>[];
      chunk.add(groupTxs[i]);
      if (i + 1 < groupTxs.length) {
        chunk.add(groupTxs[i + 1]);
      }
      pairs.add(chunk);
    }

    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Text(
              groupKey,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color:
                    isDark
                        ? const Color(0xFFA5B4FC)
                        : const Color(0xFF4338CA),
              ),
            ),
            const Text(' • '),
            Text(
              widget.currency(groupTotal),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white70 : Colors.black87,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const Text(' • '),
            Text(
              '$monthCount(M)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white70 : Colors.black87,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
      for (int rowIndex = 0; rowIndex < pairs.length; rowIndex++)
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color:
                isDark
                    ? (rowIndex % 2 == 0
                        ? const Color(0xFF131B2E)
                        : const Color(0xFF0F172A))
                    : (rowIndex % 2 == 0
                        ? const Color(0xFFF1F5F9)
                        : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? ktBorderWhite10 : Colors.black.withOpacity(0.06),
            ),
          ),
          child: Row(
            children: [
              Expanded(child: _buildCell(pairs[rowIndex][0], isDark)),
              const SizedBox(width: 12),
              Expanded(
                child:
                    pairs[rowIndex].length > 1
                        ? _buildCell(pairs[rowIndex][1], isDark)
                        : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _buildCell(Map<String, dynamic> tx, bool isDark) {
    return Row(
      children: [
        Text(
          '${tx['month']} - ',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
        ),
        Text(
          widget.currency(tx['amount']),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: isDark ? Colors.white : Colors.black,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _Platform {
  const _Platform(this.name, this.icon, this.hueOffset, this.fields);
  final String name;
  final IconData icon;
  final double hueOffset;
  final List<String> fields;

  Color tint(ColorScheme scheme) {
    if (hueOffset == 0) return scheme.primary;
    final hue = HSLColor.fromColor(scheme.primary).hue;
    return HSLColor.fromAHSL(
      1,
      (hue + hueOffset) % 360,
      .55,
      scheme.brightness == Brightness.dark ? .72 : .34,
    ).toColor();
  }
}

enum _JournalAction { refresh, add, appearance, home }
