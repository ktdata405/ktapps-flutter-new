import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core_constants.dart';
import '../core_ui_utils.dart';
import 'msi_service.dart';

class MsiReportScreen extends StatefulWidget {
  const MsiReportScreen({super.key});

  @override
  State<MsiReportScreen> createState() => _MsiReportScreenState();
}

class _MsiReportScreenState extends State<MsiReportScreen>
    with SingleTickerProviderStateMixin {
  final _service = MsiService();
  late TabController _tabController;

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
    'coin':
        _Platform('Zerodha Coin', Icons.auto_graph_rounded, Color(0xFF38BDF8), [
          'coin_quantum_liquid',
          'coin_navi_nifty',
          'coin_invesco_small',
          'coin_axis_nifty',
          'coin_birla_nifty',
          'coin_dsp_nifty',
          'coin_edelweiss_bond',
        ]),
    'groww': _Platform('Groww', Icons.bubble_chart_rounded, Color(0xFF34D399), [
      'coin_canara_small',
      'coin_quant_small',
      'coin_birla_psu',
      'coin_power_grid',
    ]),
    'govt': _Platform(
      'Govt. Schemes',
      Icons.verified_rounded,
      Color(0xFFFBBF24),
      ['ppf_account', 'ssa_account', 'nps_tier1', 'nps_tier2'],
    ),
    'nj': _Platform('NJ Wealth', Icons.trending_up_rounded, Color(0xFFF43F5E), [
      'nj_dsp_midcap',
      'nj_axis_midcap',
      'nj_invesco_midcap',
      'nj_kotak_emerging',
      'nj_nippon_growth',
    ]),
  };

  static const _platformsLayan = {
    'indmoney': _Platform(
      'INDMoney',
      Icons.query_stats_rounded,
      Color(0xFFA78BFA),
      ['ind_jio_flexi', 'ind_bandhan_small', 'ind_ntpc_green'],
    ),
  };

  bool _loading = true;
  bool _showTotal = true;
  String _user = 'Kalyan';
  int _tab = 0; // 0=This Month, 1=All Time, 2=Transaction History
  int _uxMode = 0; // 0=Table, 1=Cards, 2=Analytics, 3=Minimal
  int _monthIndex = -1;
  List<Map<String, dynamic>> _rows = [];
  final Set<String> _expandedPlatforms = {};
  String _historyCategoryFilter = 'All';

  Map<String, _Platform> get _activePlatforms =>
      _user == 'Layan' ? _platformsLayan : _platformsKalyan;
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _tab = _tabController.index);
      }
    });
    _fetch();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _currency(num amount, {bool symbol = true, bool compact = false}) {
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: symbol ? '₹ ' : '',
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
      dynamic data = await _service.fetchReport();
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
              .where((e) => e['month'] != null && e['year'] != null)
              .toList();

      final allPlatforms = {..._platformsKalyan, ..._platformsLayan};
      final allKnownFields =
          allPlatforms.values.expand((p) => p.fields).toSet();

      final mergedMap = <String, Map<String, dynamic>>{};
      for (final r in normalizedRows) {
        final key =
            "${r['user_select']}_${r['month']}_${r['year']}"
                .toLowerCase()
                .trim();
        if (mergedMap.containsKey(key)) {
          final existing = mergedMap[key]!;
          for (final f in r.keys) {
            if (f == 'month' ||
                f == 'year' ||
                f == 'user_select' ||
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

      setState(() {
        _rows = finalRows;
        _updateMonthIndex();
      });
    } catch (e) {
      if (mounted) _showToast('Failed to load report: $e', isError: true);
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
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? ktRose : ktEmerald,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      final s = m.toString().toLowerCase().trim();
      final lettersOnly = s.replaceAll(RegExp(r'[^a-z]'), '');
      if (lettersOnly.length >= 3) {
        final prefix = lettersOnly.substring(0, 3);
        for (final km in ktMonths) {
          if (km.toLowerCase() == prefix) {
            return km;
          }
        }
      }
      return null;
    }

    String? normYear(dynamic y) {
      if (y == null) return null;
      final match = RegExp(r'\b(20\d{2})\b').firstMatch(y.toString().trim());
      return match?.group(1);
    }

    final rawMonth =
        find('month') ??
        find('Month') ??
        find('MONTH') ??
        find('Period') ??
        find('PERIOD');
    final rawYear =
        find('year') ??
        find('Year') ??
        find('YEAR') ??
        find('Period') ??
        find('PERIOD');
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
    final allPlatforms = {..._platformsKalyan, ..._platformsLayan};
    for (final p in allPlatforms.values) {
      for (final f in p.fields) {
        out[f] = _num(find(f));
      }
    }
    return out;
  }

  List<Map<String, dynamic>> _userRows() {
    return _rows.where((r) {
      final u = r['user_select'].toString().toLowerCase().trim(),
          target = _user.toLowerCase();
      return u.isEmpty ||
          u == target ||
          u.startsWith(target.substring(0, 3)) ||
          target.startsWith(u);
    }).toList();
  }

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
      arguments: {...row, 'user': _user},
    );
    if (mounted) _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF070B1A) : const Color(0xFFF5F7FF),
      appBar: _buildTopBar(context),
      body:
          _loading
              ? _buildLoader()
              : LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 750;
                  return _buildBody(isMobile, constraints.maxWidth);
                },
              ),
    );
  }

  AppBar _buildTopBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      backgroundColor:
          isDark ? const Color(0xFF070B1A) : const Color(0xFFF5F7FF),
      elevation: 0,
      toolbarHeight: 70,
      iconTheme: IconThemeData(
        color: isDark ? Colors.white : const Color(0xFF1E1B4B),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF22D3EE), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MSI Insights',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  letterSpacing: -0.3,
                ),
              ),
              const Text(
                'Modern portfolio dashboard',
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
      actions: [
        ktHeaderIcon(Icons.refresh_rounded, _fetch, context: context),
        const SizedBox(width: 8),
        ktHeaderIcon(
          Icons.add_rounded,
          () => Navigator.pushNamed(context, '/msi').then((_) => _fetch()),
          context: context,
        ),
        const SizedBox(width: 8),
        ktHeaderIcon(
          Icons.home_rounded,
          () => Navigator.pushNamed(context, '/'),
          context: context,
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildLoader() => const Center(
    child: CircularProgressIndicator(
      color: Color(0xFF22D3EE),
      strokeWidth: 2.8,
    ),
  );

  Widget _buildBody(bool isMobile, double width) {
    final content =
        _tab == 2
            ? _buildTransactionHistory(isMobile)
            : _buildPortfolioUxView(isMobile, width);

    if (!isMobile) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1260),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGlassControlBar(false),
                      const SizedBox(height: 12),
                      _buildGlassHeroCard(false),
                      const SizedBox(height: 12),
                      _buildGlassTabSelector(false),
                      const SizedBox(height: 12),
                      _buildUxModeSelector(false),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(flex: 6, child: content),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGlassControlBar(true),
              const SizedBox(height: 12),
              _buildGlassHeroCard(true),
              const SizedBox(height: 12),
              _buildGlassTabSelector(true),
              const SizedBox(height: 10),
              _buildUxModeSelector(true),
              const SizedBox(height: 12),
              content,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassHeroCard(bool isMobile) {
    final userRows = _userRows();
    final total = userRows.fold<double>(0, (s, r) => s + _rowTotal(r));
    final thisMonthTotal =
        (_monthIndex >= 0 && _monthIndex < _rows.length)
            ? _rowTotal(_rows[_monthIndex])
            : 0.0;
    final avgPerMonth = userRows.isEmpty ? 0.0 : (total / userRows.length);
    double totalMf = 0;
    double totalGovt = 0;
    for (final r in userRows) {
      for (final platformEntry in _activePlatforms.entries) {
        final platform = platformEntry.value;
        final platformTotal = platform.fields.fold<double>(
          0,
          (s, f) => s + _num(r[f]),
        );
        if (platformEntry.key == 'govt' ||
            platform.name.toLowerCase().contains('govt')) {
          totalGovt += platformTotal;
        } else {
          totalMf += platformTotal;
        }
      }
    }

    final titleColor = _isDark ? Colors.white : const Color(0xFF111827);
    final mutedColor = _isDark ? Colors.white70 : const Color(0xFF6B7280);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF0E1530) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Portfolio Total',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _showTotal ? _currency(total) : '₹ •••••••',
                      style: TextStyle(
                        color: titleColor,
                        fontSize: isMobile ? 30 : 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                    Text(
                      '${userRows.length} monthly snapshots',
                      style: TextStyle(color: mutedColor, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                tooltip: _showTotal ? 'Hide amounts' : 'Show amounts',
                onPressed: () => setState(() => _showTotal = !_showTotal),
                icon: Icon(
                  _showTotal
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: _isDark ? Colors.white70 : const Color(0xFF4F46E5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metricTile(
                'This Month',
                thisMonthTotal,
                const Color(0xFF2563EB),
              ),
              _metricTile('All Time', total, const Color(0xFF7C3AED)),
              _metricTile('Avg / Month', avgPerMonth, const Color(0xFF059669)),
              _metricTile('Govt Schemes', totalGovt, const Color(0xFFD97706)),
              _metricTile('Mutual Funds', totalMf, const Color(0xFF0EA5E9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile(String label, double value, Color color) {
    return Container(
      width: 155,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF111936) : const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: _isDark ? Colors.white54 : const Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _showTotal ? _currency(value, compact: true) : '••••',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassControlBar(bool isMobile) {
    final userRows = _userRows();
    final monthRow =
        (_monthIndex >= 0 && _monthIndex < _rows.length)
            ? _rows[_monthIndex]
            : null;
    final currentIdx = monthRow != null ? userRows.indexOf(monthRow) : -1;
    final accountControl = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Portfolio:',
          style: TextStyle(
            color: Color(0xFF78716C),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        _buildUserDropdown(),
      ],
    );
    final monthControl = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Previous month',
          onPressed:
              currentIdx > 0
                  ? () => setState(
                    () => _monthIndex = _rows.indexOf(userRows[currentIdx - 1]),
                  )
                  : null,
          icon: const Icon(Icons.chevron_left_rounded, size: 20),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _isDark ? const Color(0xFF111936) : const Color(0xFFEDE9FE),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            monthRow != null
                ? '${monthRow['month']} ${monthRow['year']}'
                : 'No records',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: _isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed:
              currentIdx >= 0 && currentIdx < userRows.length - 1
                  ? () => setState(
                    () => _monthIndex = _rows.indexOf(userRows[currentIdx + 1]),
                  )
                  : null,
          icon: const Icon(Icons.chevron_right_rounded, size: 20),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: _glassCardDecoration(),
      child:
          isMobile
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  accountControl,
                  if (_tab != 2) ...[const SizedBox(height: 8), monthControl],
                ],
              )
              : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [accountControl, if (_tab != 2) monthControl],
              ),
    );
  }

  Widget _buildGlassTabSelector(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF0E1530) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
        ),
      ),
      child: Row(
        children: [
          _tabPill(0, 'This Month', isMobile),
          _tabPill(1, 'All-Time', isMobile),
          _tabPill(2, 'History', isMobile),
        ],
      ),
    );
  }

  Widget _tabPill(int idx, String label, bool isMobile) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _tab = idx);
          _tabController.animateTo(idx);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                active
                    ? (_isDark
                        ? const Color(0xFF1D2B52)
                        : const Color(0xFFE0E7FF))
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color:
                  active
                      ? (_isDark
                          ? const Color(0xFF67E8F9)
                          : const Color(0xFF4338CA))
                      : (_isDark ? Colors.white54 : const Color(0xFF64748B)),
              fontSize: isMobile ? 11 : 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUxModeSelector(bool isMobile) {
    const labels = ['A · Table', 'B · Cards', 'C · Analytics', 'D · Minimal'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(6),
      decoration: _glassCardDecoration(),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: List.generate(labels.length, (idx) {
          final active = _uxMode == idx;
          return GestureDetector(
            onTap: () => setState(() => _uxMode = idx),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 10 : 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color:
                    active
                        ? (_isDark
                            ? const Color(0xFF1D2B52)
                            : const Color(0xFFE0E7FF))
                        : (_isDark
                            ? const Color(0xFF111936)
                            : const Color(0xFFF1F5FF)),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      active
                          ? (_isDark
                              ? const Color(0xFF67E8F9)
                              : const Color(0xFF4338CA))
                          : (_isDark
                              ? const Color(0xFF1E2A4A)
                              : const Color(0xFFE0E7FF)),
                ),
              ),
              child: Text(
                labels[idx],
                style: TextStyle(
                  color:
                      active
                          ? (_isDark
                              ? const Color(0xFF67E8F9)
                              : const Color(0xFF4338CA))
                          : (_isDark
                              ? Colors.white70
                              : const Color(0xFF64748B)),
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPortfolioUxView(bool isMobile, double width) {
    final (dataMap, grandTotal, platforms) = _portfolioData();
    switch (_uxMode) {
      case 0:
        return _buildSpreadsheetUx(dataMap, grandTotal, platforms);
      case 1:
        return _buildGlassPlatformGrid(isMobile, width);
      case 2:
        return _buildAnalyticsUx(dataMap, grandTotal, platforms);
      case 3:
        return _buildMinimalUx(dataMap, grandTotal, platforms);
      default:
        return _buildGlassPlatformGrid(isMobile, width);
    }
  }

  (Map<String, dynamic>, double, List<_Platform>) _portfolioData() {
    final monthRow =
        (_monthIndex >= 0 && _monthIndex < _rows.length)
            ? _rows[_monthIndex]
            : null;
    final allTimeTotals = <String, double>{};
    if (_tab == 1) {
      for (final r in _userRows()) {
        for (final k in r.keys) {
          if (k != 'month' &&
              k != 'year' &&
              k != 'user_select' &&
              k != 'total_investment') {
            allTimeTotals[k] = (allTimeTotals[k] ?? 0) + _num(r[k]);
          }
        }
      }
    }
    final dataMap =
        _tab == 0 ? (monthRow ?? <String, dynamic>{}) : allTimeTotals;
    final platforms = _activePlatforms.values.toList();
    final grandTotal = platforms.fold<double>(
      0,
      (sum, p) =>
          sum + p.fields.fold<double>(0, (s, f) => s + _num(dataMap[f])),
    );
    return (dataMap, grandTotal, platforms);
  }

  Widget _buildSpreadsheetUx(
    Map<String, dynamic> dataMap,
    double grandTotal,
    List<_Platform> platforms,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: _glassCardDecoration(),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: TextStyle(
            color: _isDark ? Colors.white70 : const Color(0xFF475569),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
          dataTextStyle: TextStyle(
            color: _isDark ? Colors.white : const Color(0xFF111827),
            fontSize: 12,
          ),
          columnSpacing: 22,
          columns: const [
            DataColumn(label: Text('Platform')),
            DataColumn(label: Text('Funds')),
            DataColumn(label: Text('Allocation %')),
            DataColumn(label: Text('Total')),
          ],
          rows:
              platforms.map((platform) {
                final total = platform.fields.fold<double>(
                  0,
                  (s, f) => s + _num(dataMap[f]),
                );
                final allocation =
                    grandTotal == 0 ? 0 : (total / grandTotal) * 100;
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          Icon(platform.icon, color: platform.color, size: 16),
                          const SizedBox(width: 8),
                          Text(platform.name),
                        ],
                      ),
                    ),
                    DataCell(Text('${platform.fields.length}')),
                    DataCell(Text('${allocation.toStringAsFixed(1)}%')),
                    DataCell(Text(_currency(total))),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildAnalyticsUx(
    Map<String, dynamic> dataMap,
    double grandTotal,
    List<_Platform> platforms,
  ) {
    final sorted = [...platforms]..sort((a, b) {
      final at = a.fields.fold<double>(0, (s, f) => s + _num(dataMap[f]));
      final bt = b.fields.fold<double>(0, (s, f) => s + _num(dataMap[f]));
      return bt.compareTo(at);
    });
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _glassCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top allocation',
            style: TextStyle(
              color: _isDark ? Colors.white : const Color(0xFF111827),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (final p in sorted.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildAnalyticsRow(p, dataMap, grandTotal),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsRow(
    _Platform platform,
    Map<String, dynamic> dataMap,
    double grandTotal,
  ) {
    final total = platform.fields.fold<double>(
      0,
      (s, f) => s + _num(dataMap[f]),
    );
    final ratio = grandTotal == 0 ? 0.0 : (total / grandTotal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(platform.icon, color: platform.color, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                platform.name,
                style: TextStyle(
                  color: _isDark ? Colors.white70 : const Color(0xFF334155),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              _currency(total),
              style: TextStyle(
                color: _isDark ? Colors.white : const Color(0xFF111827),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: _isDark ? Colors.white10 : const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(platform.color),
          ),
        ),
      ],
    );
  }

  Widget _buildMinimalUx(
    Map<String, dynamic> dataMap,
    double grandTotal,
    List<_Platform> platforms,
  ) {
    return Container(
      width: double.infinity,
      decoration: _glassCardDecoration(),
      child: Column(
        children: [
          for (int i = 0; i < platforms.length; i++) ...[
            ListTile(
              dense: true,
              leading: Icon(platforms[i].icon, color: platforms[i].color),
              title: Text(
                platforms[i].name,
                style: TextStyle(
                  color: _isDark ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                grandTotal > 0
                    ? '${((platforms[i].fields.fold<double>(0, (s, f) => s + _num(dataMap[f])) / grandTotal) * 100).toStringAsFixed(1)}% allocation'
                    : '0.0% allocation',
              ),
              trailing: Text(
                _currency(
                  platforms[i].fields.fold<double>(
                    0,
                    (s, f) => s + _num(dataMap[f]),
                  ),
                ),
                style: TextStyle(
                  color: _isDark ? Colors.white : const Color(0xFF111827),
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () => _showMinimalDetailsSheet(platforms[i], dataMap),
            ),
            if (i != platforms.length - 1)
              Divider(
                height: 1,
                color: _isDark ? Colors.white12 : const Color(0xFFE2E8F0),
              ),
          ],
        ],
      ),
    );
  }

  void _showMinimalDetailsSheet(
    _Platform platform,
    Map<String, dynamic> dataMap,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => Container(
            decoration: BoxDecoration(
              color: _isDark ? const Color(0xFF0E1530) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(platform.icon, color: platform.color),
                    const SizedBox(width: 8),
                    Text(
                      platform.name,
                      style: TextStyle(
                        color: _isDark ? Colors.white : const Color(0xFF111827),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final field in platform.fields)
                  if (_num(dataMap[field]) > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _label(field),
                              style: TextStyle(
                                color:
                                    _isDark
                                        ? Colors.white70
                                        : const Color(0xFF334155),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _currency(_num(dataMap[field]), symbol: false),
                            style: TextStyle(
                              color:
                                  _isDark
                                      ? Colors.white
                                      : const Color(0xFF111827),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
    );
  }

  Widget _buildGlassPlatformGrid(bool isMobile, double width) {
    final monthRow =
        (_monthIndex >= 0 && _monthIndex < _rows.length)
            ? _rows[_monthIndex]
            : null;
    final allTimeTotals = <String, double>{};
    if (_tab == 1) {
      for (final r in _userRows()) {
        for (final k in r.keys) {
          if (k != 'month' &&
              k != 'year' &&
              k != 'user_select' &&
              k != 'total_investment') {
            allTimeTotals[k] = (allTimeTotals[k] ?? 0) + _num(r[k]);
          }
        }
      }
    }
    final dataMap = _tab == 0 ? (monthRow ?? {}) : allTimeTotals;
    final platforms = _activePlatforms.values.toList();
    final grandTotal = platforms.fold<double>(
      0,
      (sum, p) =>
          sum + p.fields.fold<double>(0, (s, f) => s + _num(dataMap[f])),
    );

    return Column(
      children: [
        for (final p in platforms) ...[
          _buildGlassPlatformCard(p, dataMap, width, grandTotal),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildGlassPlatformCard(
    _Platform platform,
    Map<String, dynamic> data,
    double width,
    double grandTotal,
  ) {
    final total = platform.fields.fold<double>(0, (s, f) => s + _num(data[f]));
    final fundRows =
        platform.fields.map((f) => MapEntry(_label(f), _num(data[f]))).toList();
    final isExpanded = _expandedPlatforms.contains(platform.name);
    final percentage = grandTotal > 0 ? (total / grandTotal) * 100 : 0.0;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: _glassCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedPlatforms.remove(platform.name);
                } else {
                  _expandedPlatforms.add(platform.name);
                }
              });
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: platform.color.withValues(
                          alpha: _isDark ? 0.22 : 0.10,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        platform.icon,
                        color: platform.color,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          platform.name,
                          style: TextStyle(
                            color: _isDark ? Colors.white : Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: platform.color.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${percentage.toStringAsFixed(1)}% of portfolio',
                            style: TextStyle(
                              color: _isDark ? Colors.white : platform.color,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _currency(total),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _isDark ? Colors.white : const Color(0xFF1C1917),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: Colors.grey,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value:
                  grandTotal > 0 ? (total / grandTotal).clamp(0.0, 1.0) : 0.0,
              backgroundColor:
                  _isDark ? Colors.white10 : const Color(0xFFE0E7FF),
              valueColor: AlwaysStoppedAnimation<Color>(platform.color),
              minHeight: 4,
            ),
          ),
          if (isExpanded) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Divider(
                color: _isDark ? Colors.white12 : const Color(0xFFE0E7FF),
                height: 1,
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 17),
                Expanded(
                  child: Text(
                    'Fund',
                    style: TextStyle(
                      color: _isDark ? Colors.white54 : const Color(0xFF64748B),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                Text(
                  'Amount',
                  style: TextStyle(
                    color: _isDark ? Colors.white54 : const Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (int i = 0; i < fundRows.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color:
                      _isDark
                          ? Colors.white.withValues(alpha: 0.03)
                          : const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        _isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : const Color(0xFFE0E7FF),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: platform.color.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        fundRows[i].key,
                        style: TextStyle(
                          color:
                              fundRows[i].value > 0
                                  ? (_isDark ? Colors.white70 : Colors.black87)
                                  : Colors.grey.withValues(alpha: 0.4),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      fundRows[i].value > 0
                          ? _currency(fundRows[i].value, symbol: false)
                          : '-',
                      style: TextStyle(
                        color:
                            fundRows[i].value > 0
                                ? (_isDark ? Colors.white : Colors.black87)
                                : Colors.grey,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransactionHistory(bool isMobile) {
    final rows =
        _historyRows().where((r) {
          if (_historyCategoryFilter == 'All') return true;
          final platform = _activePlatforms.values.firstWhere(
            (p) => p.name == _historyCategoryFilter,
          );
          return platform.fields.any((f) => _num(r[f]) > 0);
        }).toList();

    if (rows.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
        decoration: _glassCardDecoration(),
        child: Column(
          children: [
            Icon(
              Icons.event_note_rounded,
              size: 28,
              color: _isDark ? Colors.white38 : const Color(0xFF9AA7A2),
            ),
            const SizedBox(height: 10),
            Text(
              'No monthly records yet',
              style: TextStyle(
                color: _isDark ? Colors.white70 : const Color(0xFF78716C),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final platforms = _activePlatforms.values.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monthly history',
          style: TextStyle(
            color: _isDark ? Colors.white : const Color(0xFF1C1917),
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip(
                'All',
                _historyCategoryFilter == 'All',
                () => setState(() => _historyCategoryFilter = 'All'),
              ),
              for (final p in platforms)
                _filterChip(
                  p.name,
                  _historyCategoryFilter == p.name,
                  () => setState(() => _historyCategoryFilter = p.name),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Column(children: [for (final r in rows) _buildHistoryCard(r)]),
      ],
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> r) {
    final total = _rowTotal(r);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _glassCardDecoration().copyWith(
        border: Border(
          left: BorderSide(
            color: _isDark ? const Color(0xFF67E8F9) : const Color(0xFF4338CA),
            width: 3,
          ),
          top: BorderSide(
            color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
          ),
          right: BorderSide(
            color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
          ),
          bottom: BorderSide(
            color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: () => _showHistoryDetailsSheet(r),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E7FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.schedule_rounded,
            color: Color(0xFF4338CA),
            size: 18,
          ),
        ),
        title: Text(
          "${r['month']} ${r['year']}",
          style: TextStyle(
            color: _isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        subtitle: const Text(
          'Tap to inspect & edit',
          style: TextStyle(color: Colors.grey, fontSize: 11),
        ),
        trailing: Text(
          _currency(total),
          style: const TextStyle(
            color: Color(0xFF4338CA),
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  void _showHistoryDetailsSheet(Map<String, dynamic> r) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.78,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111113) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(26),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${r['month']} ${r['year']}",
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'Investment Breakdown',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      Text(
                        _currency(_rowTotal(r)),
                        style: const TextStyle(
                          color: Color(0xFF4338CA),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    children: [
                      for (final entry in _activePlatforms.entries) ...[
                        if (_rowTotal(r, category: entry.key) > 0)
                          _buildPlatformSummaryItem(entry.value, r, entry.key),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(26),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Close',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _editMonth(r);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4338CA),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Edit Record',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildPlatformSummaryItem(
    _Platform platform,
    Map<String, dynamic> data,
    String categoryKey,
  ) {
    final total = _rowTotal(data, category: categoryKey);
    if (total == 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF111936) : const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(platform.icon, color: platform.color, size: 18),
              const SizedBox(width: 8),
              Text(
                platform.name,
                style: TextStyle(
                  color: _isDark ? Colors.white : Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                _currency(total),
                style: TextStyle(
                  color: _isDark ? Colors.white : const Color(0xFF1C1917),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Divider(
            height: 14,
            color: _isDark ? Colors.white12 : const Color(0xFFE5E7EB),
          ),
          for (final field in platform.fields)
            if (_num(data[field]) > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _label(field),
                      style: TextStyle(
                        color:
                            _isDark ? Colors.white70 : const Color(0xFF78716C),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _currency(_num(data[field]), symbol: false),
                      style: TextStyle(
                        color: _isDark ? Colors.white : Colors.black87,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildUserDropdown() => DropdownButtonHideUnderline(
    child: DropdownButton<String>(
      value: _user,
      dropdownColor: _isDark ? const Color(0xFF0E1530) : Colors.white,
      style: TextStyle(
        color: _isDark ? Colors.white : Colors.black87,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 14,
        color: Colors.grey,
      ),
      items: const [
        DropdownMenuItem(value: 'Kalyan', child: Text('Kalyan')),
        DropdownMenuItem(value: 'Layan', child: Text('Layan')),
      ],
      onChanged: (v) {
        if (v != null) {
          setState(() {
            _user = v;
            _updateMonthIndex();
          });
        }
      },
    ),
  );

  List<Map<String, dynamic>> _historyRows() {
    final filtered = _userRows();
    return _historyAsc ? [...filtered] : filtered.reversed.toList();
  }

  bool get _historyAsc => false;

  Widget _filterChip(
    String label,
    bool active,
    VoidCallback onTap,
  ) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:
            active
                ? (_isDark ? const Color(0xFF1D2B52) : const Color(0xFFE0E7FF))
                : (_isDark ? const Color(0xFF111936) : const Color(0xFFEEF2FF)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color:
              active
                  ? (_isDark
                      ? const Color(0xFF67E8F9)
                      : const Color(0xFF4338CA))
                  : (_isDark ? Colors.white70 : const Color(0xFF6366F1)),
          fontSize: 11,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ),
  );

  BoxDecoration _glassCardDecoration() => BoxDecoration(
    color: _isDark ? const Color(0xFF0E1530) : Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: _isDark ? const Color(0xFF1E2A4A) : const Color(0xFFE0E7FF),
    ),
    boxShadow:
        _isDark
            ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ]
            : [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
  );
}

class _Platform {
  const _Platform(this.name, this.icon, this.color, this.fields);
  final String name;
  final IconData icon;
  final Color color;
  final List<String> fields;
}
