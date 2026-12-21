import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core_utils.dart';
import '../core_ui_utils.dart';
import 'package:ktppsflutter/core_constants.dart';
import 'rent_models.dart';
import 'rent_service.dart';
import 'rent_entry_screen.dart';
import 'rent_monthly_summary.dart';
import 'modern_monthly_rent_report_ui.dart';
import 'modern_list_rent_report_ui.dart';
import 'modern_detailed_rent_report_ui.dart';

class RentReportScreen extends StatefulWidget {
  const RentReportScreen({super.key});

  @override
  State<RentReportScreen> createState() => _RentReportScreenState();
}

class _RentReportScreenState extends State<RentReportScreen> {
  final RentService _service = RentService();
  List<RentRecord> _allRecords = [];
  List<RentRecord> _filteredRecords = [];
  bool _loading = false;
  String _sideFilter = 'All';
  int _reportTab = 0; // 0 = Monthly View, 1 = Detailed View, 2 = As List

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    final records = await _service.fetchRecords();
    if (!mounted) return;
    setState(() {
      _allRecords = records;
      _applyFilter();
      _loading = false;
    });
  }

  void _applyFilter() {
    if (_sideFilter == 'All') {
      _filteredRecords = List.from(_allRecords);
    } else {
      _filteredRecords = _allRecords.where((r) => r.side == _sideFilter).toList();
    }
    _filteredRecords.sort((a, b) => _parseDate(b.date).compareTo(_parseDate(a.date)));
  }

  DateTime _parseDate(String dateStr) {
    try {
      return DateFormat('dd/MMM/yyyy').parse(dateStr);
    } catch (e) {
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return getIndiaTime();
      }
    }
  }

  double get _totalCollected => _filteredRecords.fold(0, (sum, item) => sum + item.totalPaid);
  double get _pendingAmount => _filteredRecords.fold(0, (sum, item) => sum + item.balanceAmount);

  List<RentMonthlySummary> get _monthlySummaries {
    final map = <String, RentMonthlySummary>{};
    for (final record in _filteredRecords) {
      final date = _parseDate(record.date);
      final monthKey = DateFormat('MMMM yyyy').format(date);
      final sortDate = DateTime(date.year, date.month, 1);

      final summary = map.putIfAbsent(monthKey, () => RentMonthlySummary(monthKey, sortDate));
      summary.rentAmount += record.rentAmount;
      summary.paidAmount += record.paidAmount;
      summary.balanceAmount += record.balanceAmount;
      summary.powerBill += record.powerBill;
      summary.waterBill += record.waterBill;
      summary.adjustAmount += record.adjustAmount;
      summary.totalPaid += record.totalPaid;
      summary.count++;
      summary.records.add(record);
    }
    final list = map.values.toList();
    list.sort((a, b) => b.sortDate.compareTo(a.sortDate));
    return list;
  }

  String _formatCurrency(Object? amount, {int decimals = 0}) {
    final n = double.tryParse('${amount ?? 0}') ?? 0;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: decimals,
    ).format(n);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? ktBgDark : ktLightScaffoldBg,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildStats(),
                const SizedBox(height: 4),
                _buildReportTabBar(context),
                const SizedBox(height: 8),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchData,
                    color: ktPrimary,
                    child: _loading && _allRecords.isEmpty
                        ? const Center(child: CircularProgressIndicator(color: ktPrimary))
                        : _filteredRecords.isEmpty
                            ? _buildEmptyState()
                            : ListView(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                children: [
                                  if (_reportTab == 0)
                                    _buildMonthlyView()
                                  else if (_reportTab == 1)
                                    _buildDetailedView()
                                  else
                                    _buildListView(),
                                ],
                              ),
                  ),
                ),
              ],
            ),
          ),
          if (_loading) _buildLoader(),
        ],
      ),
    );
  }

  Widget _buildReportTabBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? ktCardBg : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? ktPanelBorder : Colors.black.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _reportTab = 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _reportTab == 0 ? ktPrimary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Monthly', style: TextStyle(color: _reportTab == 0 || isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _reportTab = 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _reportTab == 2 ? ktPrimary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('As List', style: TextStyle(color: _reportTab == 2 || isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _reportTab = 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _reportTab == 1 ? ktPrimary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Detailed', style: TextStyle(color: _reportTab == 1 || isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyView() {
    return ModernMonthlyRentReportUI(
      summaries: _monthlySummaries,
      onMonthTap: _showMonthDetails,
      formatCurrency: _formatCurrency,
    );
  }

  Widget _buildListView() {
    return ModernListRentReportUI(
      summaries: _monthlySummaries,
      records: _filteredRecords,
      onRowTap: _showRecordDetails,
      formatCurrency: _formatCurrency,
    );
  }

  Widget _buildDetailedView() {
    return ModernDetailedRentReportUI(
      summaries: _monthlySummaries,
      onRowTap: _showRecordDetails,
      formatCurrency: _formatCurrency,
    );
  }

  void _showMonthDetails(RentMonthlySummary summary) {
    final sideColor = ktPrimary;
    final fmt = NumberFormat('#,##,###');

    ktShowDetailsSheet(
      context: context,
      title: '${summary.monthKey} Rent Summary',
      icon: Icons.calendar_month_rounded,
      themeColor: sideColor,
      details: [
        {'label': 'Month', 'value': summary.monthKey},
        {'label': 'Total Entries', 'value': '${summary.count}'},
        {'label': 'Rent Amount', 'value': '₹${fmt.format(summary.rentAmount)}'},
        {'label': 'Rent Paid', 'value': '₹${fmt.format(summary.paidAmount)}', 'color': ktEmerald},
        {'label': 'Power Bill', 'value': '₹${fmt.format(summary.powerBill)}', 'color': ktAmber},
        {'label': 'Water Bill', 'value': '₹${fmt.format(summary.waterBill)}', 'color': ktBlue},
        {'label': 'Adjustment', 'value': '₹${fmt.format(summary.adjustAmount)}', 'color': ktViolet},
        {'label': 'Balance Deduct', 'value': '₹${fmt.format(summary.balanceAmount)}', 'color': ktRose},
        {'label': 'Total Paid', 'value': '₹${fmt.format(summary.totalPaid)}', 'color': ktTeal500, 'isHighlight': true},
      ],
      actions: [],
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios_new, color: isDark ? ktWhite : Colors.black87, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Rent Report',
              style: TextStyle(color: isDark ? ktWhite : Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            offset: const Offset(0, 40),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? ktCardBg : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ktBorderWhite10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_sideFilter, style: const TextStyle(color: ktAmber500, fontSize: 12, fontWeight: FontWeight.bold)),
                  const Icon(Icons.keyboard_arrow_down, color: ktPink500, size: 14),
                ],
              ),
            ),
            onSelected: (val) {
              setState(() {
                _sideFilter = val;
                _applyFilter();
              });
            },
            itemBuilder: (context) => ['All', 'Kalyan', 'Srikanth']
                .map((e) => PopupMenuItem(value: e, child: Text(e, style: TextStyle(color: isDark ? ktWhite : Colors.black87, fontSize: 13))))
                .toList(),
            color: isDark ? ktCardBg : Colors.white,
          ),
          const SizedBox(width: 8),
          ktHeaderIcon(Icons.add, () => Navigator.pushNamed(context, '/rent').then((_) => _fetchData())),
          const SizedBox(width: 8),
          ktHeaderIcon(Icons.home_rounded, () => Navigator.popUntil(context, (route) => route.isFirst)),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _statItem('Total Rent Collected', _totalCollected, ktEmerald),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statItem('Pending Balance', _pendingAmount, ktRose),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, double value, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? ktCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ktBorderWhite10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: isDark ? ktTextGray500 : Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            '₹${NumberFormat('#,##,###').format(value)}',
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  void _showRecordDetails(RentRecord record) {
    final sideColor = record.side == 'Kalyan' ? ktPrimary : ktSecondary;
    final fmt = NumberFormat('#,##,###');

    ktShowDetailsSheet(
      context: context,
      title: 'Rent Details',
      icon: Icons.receipt_long_rounded,
      themeColor: sideColor,
      details: [
        {'label': 'Date', 'value': ktFormatDate(ktParseDate(record.date) ?? getIndiaTime())},
        {'label': 'Side', 'value': record.side},
        {'label': 'Rent Amount', 'value': '₹${fmt.format(record.rentAmount)}'},
        {'label': 'Rent Paid', 'value': '₹${fmt.format(record.paidAmount)}'},
        {'label': 'Power Bill', 'value': '₹${fmt.format(record.powerBill)}', 'color': ktAmber},
        {'label': 'Water Bill', 'value': '₹${fmt.format(record.waterBill)}', 'color': ktBlue},
        {'label': 'Adjustment', 'value': '₹${fmt.format(record.adjustAmount)}', 'color': ktEmerald},
        {'label': 'Balance Deduct', 'value': '₹${fmt.format(record.balanceAmount)}', 'color': ktRose},
        {'label': 'Total Paid', 'value': '₹${fmt.format(record.totalPaid)}', 'color': ktTeal500, 'isHighlight': true},
      ],
      footerNote: (record.remarks.isNotEmpty && record.remarks != '-') ? record.remarks : null,
      actions: [
        ktDeleteButton(
          onPressed: () {
            Navigator.pop(context);
            _deleteRecord(record);
          },
        ),
        const SizedBox(width: 8),
        ktEditButton(
          onPressed: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RentEntryScreen(editRecord: record)),
            ).then((_) => _fetchData());
          },
        ),
      ],
    );
  }

  Future<void> _deleteRecord(RentRecord record) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? ktCardBg : Colors.white,
        title: Text('Delete Record', style: TextStyle(color: isDark ? ktWhite : Colors.black87)),
        content: Text('Are you sure you want to delete this record?', style: TextStyle(color: isDark ? ktTextGray500 : Colors.black54)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: ktRose))),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _loading = true);
      await _service.deleteRecord(record.date, record.side);
      _fetchData();
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: ktTextGray500),
          SizedBox(height: 16),
          Text('No records found', style: TextStyle(color: ktTextGray500)),
        ],
      ),
    );
  }

  Widget _buildLoader() => Positioned.fill(
        child: Container(
          color: Colors.black.withValues(alpha: 0.6),
          child: const Center(child: CircularProgressIndicator(color: ktPrimary)),
        ),
      );
}
