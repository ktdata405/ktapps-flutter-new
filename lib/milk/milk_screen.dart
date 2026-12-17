import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core_constants.dart';
import '../core_utils.dart';
import '../core_ui_utils.dart';
import 'milk_models.dart';
import 'milk_report_screen.dart';
import 'milk_service.dart';

// ── Configuration ────────────────────────────────────────────────────────────
const _unitPrice = 80.0;
const _defaultMorning = 1.5;
const _defaultEvening = 0.5;

class BulkRowItem {
  final DateTime date;
  final TextEditingController morningController;
  final TextEditingController eveningController;
  final TextEditingController remarksController;
  bool isSaved;

  BulkRowItem({
    required this.date,
    required double defaultMorning,
    required double defaultEvening,
    String remarks = '',
    this.isSaved = false,
  })  : morningController = TextEditingController(text: defaultMorning.toString()),
        eveningController = TextEditingController(text: defaultEvening.toString()),
        remarksController = TextEditingController(text: remarks);

  void dispose() {
    morningController.dispose();
    eveningController.dispose();
    remarksController.dispose();
  }
}

// ════════════════════════════════════════════════════════════════════════════
// MilkScreen
// ════════════════════════════════════════════════════════════════════════════
class MilkScreen extends StatefulWidget {
  final DateTime? initialDate;
  const MilkScreen({super.key, this.initialDate});

  @override
  State<MilkScreen> createState() => _MilkScreenState();
}

class _MilkScreenState extends State<MilkScreen> {
  final MilkService _milkService = MilkService();

  // ── date & mode ──────────────────────────────────────────────────────────
  DateTime _selectedDate = getIndiaTime();
  String _saveStatus = 'checking'; // checking, saved, draft, no-data
  bool _isLoading = false;
  String _loadingText = '';
  bool _isBulkEntry = false; // false = Single Entry, true = Bulk Entry

  // ── inputs (Single Entry) ────────────────────────────────────────────────
  final TextEditingController _morningController =
      TextEditingController(text: _defaultMorning.toString());
  final TextEditingController _eveningController =
      TextEditingController(text: _defaultEvening.toString());
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _dailyCostController = TextEditingController();
  final TextEditingController _advancePaidController = TextEditingController();
  final TextEditingController _amountTakenController = TextEditingController();
  bool _isDailyCostManual = false;
  String _collectionMode = 'both';
  final ScrollController _collectionModeScrollController = ScrollController();

  // ── calendar accordion & dates ────────────────────────────────────────────
  bool _calendarOpen = false;
  final List<String> _existingDates = [];

  // ── inputs (Bulk Entry) ──────────────────────────────────────────────────
  DateTime _bulkStartDate = DateTime(getIndiaTime().year, getIndiaTime().month, 1);
  DateTime _bulkEndDate = getIndiaTime();
  final List<BulkRowItem> _bulkRows = [];
  bool _showOnlyMissingData = true;

  List<BulkRowItem> get _filteredBulkRows {
    final sorted = List<BulkRowItem>.from(_bulkRows)..sort((a, b) {
      final aHas = _existingDates.contains(_fmtDDMMMYYYY(a.date));
      final bHas = _existingDates.contains(_fmtDDMMMYYYY(b.date));
      if (aHas == bHas) return a.date.compareTo(b.date);
      return aHas ? 1 : -1; // Unsaved (false) comes before saved (true)
    });

    if (!_showOnlyMissingData) return sorted;
    return sorted.where((item) {
      final dateStr = _fmtDDMMMYYYY(item.date);
      return !_existingDates.contains(dateStr);
    }).toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate!;
    }
    _initBulkRows();
    _fetchDataForDate(_selectedDate);
    _morningController.addListener(_calculateDaily);
    _eveningController.addListener(_calculateDaily);
  }

  @override
  void dispose() {
    _morningController.dispose();
    _eveningController.dispose();
    _remarksController.dispose();
    _dailyCostController.dispose();
    _advancePaidController.dispose();
    _amountTakenController.dispose();
    _collectionModeScrollController.dispose();
    for (var r in _bulkRows) {
      r.dispose();
    }
    super.dispose();
  }

  final Map<String, MilkRecord> _monthRecordMap = {};

  void _initBulkRows() {
    for (var r in _bulkRows) {
      r.dispose();
    }
    _bulkRows.clear();
    DateTime current = _bulkStartDate;
    while (!current.isAfter(_bulkEndDate) && _bulkRows.length < 35) {
      final dateStr = _fmtDDMMMYYYY(current);
      double m = _defaultMorning;
      double e = _defaultEvening;
      String rem = '';
      bool saved = false;

      if (_monthRecordMap.containsKey(dateStr)) {
        final rec = _monthRecordMap[dateStr]!;
        m = rec.morning;
        e = rec.evening;
        rem = rec.remarks;
        saved = true;
      }

      _bulkRows.add(BulkRowItem(
        date: current,
        defaultMorning: m,
        defaultEvening: e,
        remarks: rem,
        isSaved: saved,
      ));
      current = current.add(const Duration(days: 1));
    }
  }

  Future<void> _fetchBulkRecords() async {
    try {
      final sheetName = _sheetNameFromDate(_bulkStartDate);
      final res = await _milkService.fetchReport(
        month: ktMonths[_bulkStartDate.month - 1],
        year: _bulkStartDate.year,
      );
      final rows = (res['data'] as List? ?? [])
          .map((r) => MilkRecord.fromJson(r as Map<String, dynamic>))
          .toList();

      if (mounted) {
        setState(() {
          _monthRecordMap.clear();
          _existingDates.clear();
          for (var rec in rows) {
            if (rec.date.isNotEmpty) {
              _monthRecordMap[rec.date] = rec;
              _existingDates.add(rec.date);
            }
          }

          for (var item in _bulkRows) {
            final dateStr = _fmtDDMMMYYYY(item.date);
            if (_monthRecordMap.containsKey(dateStr)) {
              final rec = _monthRecordMap[dateStr]!;
              item.morningController.text = rec.morning.toString();
              item.eveningController.text = rec.evening.toString();
              item.remarksController.text = rec.remarks;
              item.isSaved = true;
            }
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching bulk records: $e');
    }
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  int get _bulkDaysCount {
    if (_bulkEndDate.isBefore(_bulkStartDate)) return 1;
    return _bulkEndDate.difference(_bulkStartDate).inDays + 1;
  }

  String _fmtDDMMMYYYY(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${ktMonths[d.month - 1]}/${d.year}';
  }

  String _sheetNameFromDate(DateTime d) {
    return '${ktMonths[d.month - 1]} ${d.year}';
  }

  double get _morningValue => double.tryParse(_morningController.text) ?? 0;
  double get _eveningValue => double.tryParse(_eveningController.text) ?? 0;
  double get _dailyTotal => _morningValue + _eveningValue;

  double get _dailyCost {
    if (_isDailyCostManual) {
      return double.tryParse(_dailyCostController.text) ?? 0;
    }
    return _dailyTotal * _unitPrice;
  }

  void _calculateDaily() {
    if (!_isDailyCostManual) {
      setState(() {});
    }
  }

  // ── API: fetch ────────────────────────────────────────────────────────────
  Future<void> _fetchDataForDate(DateTime date) async {
    setState(() {
      _isLoading = true;
      _loadingText = 'Fetching Data';
      _saveStatus = 'checking';
    });
    try {
      final sheetName = _sheetNameFromDate(date);
      final formattedDate = _fmtDDMMMYYYY(date);

      final dataResult = await _milkService.fetchDataForDate(formattedDate, sheetName);
      final datesResult = (dataResult['dates'] as List? ?? []).cast<String>();
      final rows = dataResult['rows'] as List;

      _existingDates.clear();
      _existingDates.addAll(datesResult);

      if (rows.isNotEmpty) {
        final record = MilkRecord.fromJson(rows.first);
        _morningController.text = record.morning.toString();
        _eveningController.text = record.evening.toString();
        _collectionMode = record.morning == 0 && record.evening == 0
            ? 'no_milk'
            : record.morning == 0
                ? 'evening_only'
                : record.evening == 0
                    ? 'morning_only'
                    : 'both';
        _remarksController.text = record.remarks;
        _advancePaidController.text = record.advancePaid == 0 ? '' : record.advancePaid.toStringAsFixed(2);
        _amountTakenController.text = record.amountTaken == 0 ? '' : record.amountTaken.toStringAsFixed(2);

        setState(() {
          _saveStatus = record.stage.toLowerCase() == 'draft' ? 'draft' : 'saved';
        });
      } else {
        _morningController.text = _defaultMorning.toString();
        _eveningController.text = _defaultEvening.toString();
        _collectionMode = 'both';
        _remarksController.clear();
        _advancePaidController.clear();
        _amountTakenController.clear();
        setState(() => _saveStatus = 'no-data');
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
      setState(() => _saveStatus = 'no-data');
    } finally {
      setState(() => _isLoading = false);
    }
  }



  void _clearInputs() {
    setState(() {
      _morningController.text = _defaultMorning.toString();
      _eveningController.text = _defaultEvening.toString();
      _collectionMode = 'both';
      _remarksController.clear();
      _advancePaidController.clear();
      _amountTakenController.clear();
    });
  }

  void _changeDate(int days) {
    final next = _selectedDate.add(Duration(days: days));
    if (next.isAfter(getIndiaTime())) return;
    setState(() => _selectedDate = next);
    _fetchDataForDate(next);
  }

  Future<void> _saveMilkData(String status) async {
    final morning = _morningValue;
    final evening = _eveningValue;
    final remarks = _remarksController.text;
    final advancePaid = double.tryParse(_advancePaidController.text) ?? 0;
    final amountTaken = double.tryParse(_amountTakenController.text) ?? 0;
    final normalizedStage =
        status.toLowerCase() == 'draft' ? 'draft' : 'completed';
    final dailyCost = _dailyCost;

    if (_selectedDate.year == 0) {
      _showAlert('Error', 'Please select a date', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingText = 'Saving...';
    });

    final date = _fmtDDMMMYYYY(_selectedDate);
    final payload = {
      'type': 'milk',
      'action': 'add',
      'date': date,
      'morning': morning,
      'evening': evening,
      'unitPrice': _unitPrice,
      'dailyCost': dailyCost,
      'advancePaid': advancePaid,
      'amountTaken': amountTaken,
      'remarks': remarks,
      'stage': normalizedStage,
      'sheetName': _sheetNameFromDate(_selectedDate),
    };

    try {
      await _milkService.saveData(payload);
      setState(() {
        _saveStatus = normalizedStage == 'draft' ? 'draft' : 'saved';
      });
      _showAlert('Success', 'Data saved successfully!');
      _clearInputs();
      final nextDay = _selectedDate.add(const Duration(days: 1));
      if (!nextDay.isAfter(getIndiaTime())) {
        setState(() => _selectedDate = nextDay);
        await _fetchDataForDate(nextDay);
      }
    } catch (e) {
      _showAlert('Error', 'Error saving data: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSingleBulkRow(BulkRowItem item) async {
    final morning = double.tryParse(item.morningController.text) ?? 0;
    final evening = double.tryParse(item.eveningController.text) ?? 0;
    final remarks = item.remarksController.text;
    final dateStr = _fmtDDMMMYYYY(item.date);
    final dailyCost = (morning + evening) * _unitPrice;

    setState(() {
      _isLoading = true;
      _loadingText = 'Saving record for $dateStr...';
    });

    try {
      final payload = {
        'type': 'milk',
        'action': 'add',
        'date': dateStr,
        'morning': morning,
        'evening': evening,
        'unitPrice': _unitPrice,
        'dailyCost': dailyCost,
        'advancePaid': 0,
        'amountTaken': 0,
        'remarks': remarks,
        'stage': 'completed',
        'sheetName': _sheetNameFromDate(item.date),
      };
      await _milkService.saveData(payload);
      setState(() {
        item.isSaved = true;
      });
      _showAlert('Success', 'Saved record for $dateStr');
      _fetchBulkRecords();
    } catch (e) {
      _showAlert('Error', 'Failed to save: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveAllBulkRows() async {
    final rowsToSave = _filteredBulkRows;
    if (rowsToSave.isEmpty) {
      _showAlert('Info', 'No missing days to save');
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingText = 'Saving all bulk records...';
    });

    try {
      final List<Map<String, dynamic>> records = [];
      for (var item in rowsToSave) {
        final morning = double.tryParse(item.morningController.text) ?? 0;
        final evening = double.tryParse(item.eveningController.text) ?? 0;
        final remarks = item.remarksController.text;
        final dateStr = _fmtDDMMMYYYY(item.date);
        final dailyCost = (morning + evening) * _unitPrice;
        records.add({
          'date': dateStr,
          'morning': morning,
          'evening': evening,
          'unitPrice': _unitPrice,
          'dailyCost': dailyCost,
          'advancePaid': 0,
          'amountTaken': 0,
          'remarks': remarks,
          'stage': 'completed',
        });
      }

      await _milkService.saveBulkData(records);
      _showAlert('Success', 'Successfully saved all ${rowsToSave.length} bulk records!');
      _fetchBulkRecords();
    } catch (e) {
      _showAlert('Error', 'Error saving all bulk data: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAlert(String title, String message, {bool isError = false}) {
    if (!mounted) return;
    ktShowCustomToast(context, '$title: $message');
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: getIndiaTime(),
      builder: (ctx, child) => Theme(
          data: ThemeData.dark()
              .copyWith(colorScheme: const ColorScheme.dark(primary: ktPrimary)),
          child: child!),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _fetchDataForDate(picked);
    }
  }

  Future<void> _pickBulkStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _bulkStartDate,
      firstDate: DateTime(2020),
      lastDate: getIndiaTime(),
      builder: (ctx, child) => Theme(
          data: ThemeData.dark()
              .copyWith(colorScheme: const ColorScheme.dark(primary: ktPrimary)),
          child: child!),
    );
    if (picked != null) {
      setState(() {
        _bulkStartDate = picked;
        if (_bulkEndDate.isBefore(_bulkStartDate)) {
          _bulkEndDate = _bulkStartDate;
        }
        _initBulkRows();
      });
      _fetchBulkRecords();
    }
  }

  Future<void> _pickBulkEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _bulkEndDate,
      firstDate: _bulkStartDate,
      lastDate: getIndiaTime(),
      builder: (ctx, child) => Theme(
          data: ThemeData.dark()
              .copyWith(colorScheme: const ColorScheme.dark(primary: ktPrimary)),
          child: child!),
    );
    if (picked != null) {
      setState(() {
        _bulkEndDate = picked;
        _initBulkRows();
      });
      _fetchBulkRecords();
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? ktBgDark : ktLightScaffoldBg,
      appBar: _buildAppBar(context),
      body: Stack(children: [
        _buildBgGlows(),
        Column(children: [
          Expanded(
              child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(children: [
              _buildEntryTypeChipGroup(),
              const SizedBox(height: 12),
              if (!_isBulkEntry) ...[
                _buildDateNavigator(),
                const SizedBox(height: 12),
                _buildCollectionModeSelector(),
                const SizedBox(height: 10),
                _buildCollectionInputs(),
                const SizedBox(height: 12),
                _buildTotalsCard(),
                const SizedBox(height: 12),
                _buildAdjustmentsInput(),
                const SizedBox(height: 12),
                _buildRemarksInput(),
              ] else ...[
                _buildBulkDateRangeSelector(),
                const SizedBox(height: 12),
                ..._filteredBulkRows.asMap().entries.map((e) => _buildBulkRowItemCard(e.value, e.key)),
              ],
            ]),
          )),
          _isBulkEntry ? _buildBulkBottomBar() : _buildBottomBar(),
        ]),
        if (_calendarOpen && !_isBulkEntry)
          Positioned(
            top: 8,
            right: 16,
            child: _buildCalendarAccordion(),
          ),
        if (_isLoading) _buildLoader(),
      ]),
    );
  }

  Widget _buildBgGlows() {
    return Stack(children: [
      Positioned(
          top: -60,
          left: -60,
          child: _glowCircle(const Color(0xFF6366F1), 0.2)),
      Positioned(
          bottom: -60,
          right: -60,
          child: _glowCircle(const Color(0xFF3B82F6), 0.2)),
    ]);
  }

  Widget _glowCircle(Color color, double opacity) => Container(
        width: 400,
        height: 400,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
              colors: [color.withValues(alpha: opacity), Colors.transparent]),
        ),
      );

  AppBar _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      backgroundColor: isDark ? ktBgDark.withValues(alpha: 0.9) : Colors.white,
      elevation: 0,
      titleSpacing: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF3B82F6)]),
          boxShadow: [
            BoxShadow(color: ktPrimary.withValues(alpha: 0.3), blurRadius: 8)
          ],
        ),
        child: const Icon(Icons.water_drop, color: Colors.white, size: 20),
      ),
      title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(KtStrings.milkBill,
                style: TextStyle(
                    color: isDark ? ktTextWhite : Colors.black87,
                    fontSize: 17,
                    fontWeight: FontWeight.w800)),
            Text(KtStrings.dailyTracker,
                style: TextStyle(color: isDark ? ktTextGray400 : Colors.black54, fontSize: 10)),
          ]),
      actions: [
        ktHeaderIcon(
            Icons.bar_chart_rounded,
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MilkReportScreen())),
            context: context),
        const SizedBox(width: 8),
        ktHeaderIcon(Icons.home_rounded, () => Navigator.pop(context), context: context),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Single and Bulk Entry Chip Group (Tabs) ────────────────────────────────
  Widget _buildEntryTypeChipGroup() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? ktCardBg : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ktPanelBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isBulkEntry = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !_isBulkEntry ? ktPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text('Single',
                    style: TextStyle(
                        color: !_isBulkEntry ? Colors.white : ktTextGray400,
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _isBulkEntry = true);
                _fetchBulkRecords();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _isBulkEntry ? ktPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text('Bulk',
                    style: TextStyle(
                        color: _isBulkEntry ? Colors.white : ktTextGray400,
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateNavigator() => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? ktCardBg : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ktPanelBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(KtStrings.dateLabel,
              style: TextStyle(
                  color: ktTextGray500,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8)),
          const SizedBox(height: 10),
          Row(children: [
            _navBtn(Icons.chevron_left, () => _changeDate(-1)),
            Expanded(
                child: GestureDetector(
              onTap: _pickDate,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.calendar_month_outlined,
                      color: ktTextGray400, size: 19),
                  const SizedBox(width: 10),
                  Text(ktFormatDate(_selectedDate),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: ktTextWhite,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                  const SizedBox(width: 8),
                  const Icon(Icons.keyboard_arrow_down,
                      color: ktTextGray400, size: 18),
                ]),
              ),
            )),
            _navBtn(Icons.chevron_right, () => _changeDate(1)),
          ]),
          const SizedBox(height: 8),
          Center(child: _saveStatusBadge()),
        ]),
      );

  Widget _navBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF12284F), Color(0xFF11306B)]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x334A7CFF)),
          ),
          child: Icon(icon, color: ktTextWhite, size: 22),
        ),
      );

  Widget _saveStatusBadge() {
    Color bg, tc, bc;
    String label;
    switch (_saveStatus) {
      case 'saved':
        bg = ktEmerald.withValues(alpha: 0.15);
        tc = ktEmerald;
        bc = ktEmerald.withValues(alpha: 0.4);
        label = '● Saved';
      case 'draft':
        bg = ktOrange.withValues(alpha: 0.15);
        tc = ktOrange;
        bc = ktOrange.withValues(alpha: 0.4);
        label = '● Draft';
      case 'no-data':
        bg = ktRose.withValues(alpha: 0.15);
        tc = ktRose;
        bc = ktRose.withValues(alpha: 0.4);
        label = '● No Data';
      default:
        bg = ktTextGray500.withValues(alpha: 0.15);
        tc = ktTextGray400;
        bc = ktTextGray500.withValues(alpha: 0.3);
        label = '● Checking...';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: bc)),
      child: Text(label,
          style: TextStyle(
              color: tc,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6)),
    );
  }

  Widget _buildCalendarAccordion() => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 315),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0A1222) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ktPanelBorder),
          ),
          child: Column(children: [
            GestureDetector(
              onTap: () => setState(() => _calendarOpen = !_calendarOpen),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(children: [
                  Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          color: ktCyan.withValues(alpha: 0.1)),
                      child: const Icon(Icons.calendar_month,
                          color: ktCyan, size: 14)),
                  const SizedBox(width: 9),
                  Text(_sheetNameFromDate(_selectedDate),
                      style: const TextStyle(
                          color: ktTextWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _calendarOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down,
                        color: ktTextWhite, size: 18),
                  ),
                ]),
              ),
            ),
            if (_calendarOpen) ...[
              const Divider(height: 1, color: ktBorderWhite5),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(7, 7, 7, 4),
                    child: _buildCalGrid(),
                  ),
                ),
              ),
            ],
          ]),
        ),
      );

  Widget _buildCalGrid() {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final year = _selectedDate.year;
    final month = _selectedDate.month;
    final firstDay = DateTime(year, month, 1).weekday % 7;
    final daysInMonth = DateTime(year, month + 1, 0).day;

    return Column(children: [
      Row(
          children: days
              .map((d) => Expanded(
                    child: Center(
                        child: Text(d,
                            style: const TextStyle(
                                color: ktTextGray500,
                                fontSize: 7,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2))),
                  ))
              .toList()),
      const SizedBox(height: 2),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 1,
            crossAxisSpacing: 1,
            childAspectRatio: 1.0),
        itemCount: firstDay + daysInMonth,
        itemBuilder: (ctx, i) {
          if (i < firstDay) return const SizedBox.shrink();
          final day = i - firstDay + 1;
          final dayStr = day.toString().padLeft(2, '0');
          final fullDate = '$dayStr/${ktMonths[month - 1]}/$year';
          final hasData = _existingDates.contains(fullDate);
          final isSel = day == _selectedDate.day;

          Color bg, tc;
          Color? bc;
          if (isSel) {
            bg = ktPrimary;
            tc = Colors.white;
            bc = ktPrimary;
          } else if (hasData) {
            bg = ktEmerald.withValues(alpha: 0.15);
            tc = ktEmerald;
            bc = ktEmerald.withValues(alpha: 0.2);
          } else {
            bg = Colors.white.withValues(alpha: 0.02);
            tc = ktTextGray400;
            bc = null;
          }
          return GestureDetector(
            onTap: () {
              final nd = DateTime(year, month, day);
              if (!nd.isAfter(getIndiaTime())) {
                setState(() => _selectedDate = nd);
                _fetchDataForDate(nd);
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(5),
                border: bc != null ? Border.all(color: bc) : null,
              ),
              child: Center(
                  child: Text('$day',
                      style: TextStyle(
                          color: tc,
                          fontSize: 11,
                          fontWeight: FontWeight.w600))),
            ),
          );
        },
      ),
    ]);
  }

  Widget _buildCollectionModeSelector() {
    const modes = <(String, String)>[
      ('both', 'Regular'),
      ('morning_only', 'M'),
      ('evening_only', 'E'),
      ('no_milk', 'N/A'),
    ];
    return SizedBox(
      height: 44,
      width: double.infinity,
      child: ListView.separated(
        controller: _collectionModeScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: modes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final mode = modes[index];
          final selected = _collectionMode == mode.$1;
          return ChoiceChip(
            label: Text(mode.$2),
            selected: selected,
            onSelected: (_) => _setCollectionMode(mode.$1),
            selectedColor: ktPrimary.withValues(alpha: 0.28),
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? ktCardBg
                : Colors.white,
            labelStyle: TextStyle(
              color: selected ? ktPrimary : ktTextGray400,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide(
              color: selected ? ktPrimary : ktPanelBorder,
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  void _setCollectionMode(String mode) {
    if (mode == _collectionMode) return;
    final previousMode = _collectionMode;
    setState(() => _collectionMode = mode);
    switch (mode) {
      case 'no_milk':
        _morningController.text = '0';
        _eveningController.text = '0';
        break;
      case 'morning_only':
        if (previousMode == 'no_milk' || _morningValue <= 0) {
          _morningController.text = _defaultMorning.toString();
        }
        _eveningController.text = '0';
        break;
      case 'evening_only':
        _morningController.text = '0';
        if (previousMode == 'no_milk' || _eveningValue <= 0) {
          _eveningController.text = _defaultEvening.toString();
        }
        break;
      case 'both':
        if (_morningValue <= 0) {
          _morningController.text = _defaultMorning.toString();
        }
        if (_eveningValue <= 0) {
          _eveningController.text = _defaultEvening.toString();
        }
        break;
    }
  }

  Widget _buildCollectionInputs() {
    final showMorning = _collectionMode != 'evening_only';
    final showEvening = _collectionMode != 'morning_only';
    final fields = <Widget>[];
    if (showMorning) {
      fields.add(Expanded(
        child: _buildCollectionInput(
          label: KtStrings.morningCollection,
          icon: Icons.wb_sunny_rounded,
          controller: _morningController,
          iconColor: ktPrimary,
        ),
      ));
    }
    if (showMorning && showEvening) fields.add(const SizedBox(width: 12));
    if (showEvening) {
      fields.add(Expanded(
        child: _buildCollectionInput(
          label: KtStrings.eveningCollection,
          icon: Icons.nightlight_round,
          controller: _eveningController,
          iconColor: ktPrimary,
        ),
      ));
    }
    return Row(children: fields);
  }

  Widget _buildCollectionInput({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required Color iconColor,
  }) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? ktCardBg.withValues(alpha: 0.6) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  color: ktTextGray500,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ktBorderWhite10),
            ),
            child: Row(children: [
              Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Icon(icon, color: iconColor, size: 18)),
              Expanded(
                  child: TextField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                ],
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: ktTextWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: '0.0',
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
              )),
            ]),
          ),
        ]),
      );

  Widget _buildTotalsCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ktPrimary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ktPrimary.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          Expanded(
              child: _totalItem(KtStrings.dailyTotal,
                  '${_dailyTotal.toStringAsFixed(1)} L', ktTextWhite)),
          Expanded(
              child: _totalItem(
                  KtStrings.unitPrice, '₹${_unitPrice.toInt()}', ktTextWhite)),
          Expanded(
              child: _totalItem(
                  KtStrings.dailyCost, '₹${_dailyCost.toStringAsFixed(2)}', ktEmerald)),
        ]),
      );

  Widget _totalItem(String label, String value, Color valueColor) => Column(
        children: [
          Text(label,
              style: const TextStyle(
                  color: ktTextGray500,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: valueColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace')),
        ],
      );

  Widget _buildAdjustmentsInput() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? ktCardBg.withValues(alpha: 0.6) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ktWhite.withValues(alpha: 0.1)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(KtStrings.adjustmentsOptional,
              style: TextStyle(
                  color: ktTextGray500,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAdjustmentField(
                  label: KtStrings.advanceGiven,
                  controller: _advancePaidController,
                  icon: Icons.upload_outlined,
                  color: ktCyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAdjustmentField(
                  label: KtStrings.amountTaken,
                  controller: _amountTakenController,
                  icon: Icons.download_outlined,
                  color: ktRose,
                ),
              ),
            ],
          ),
        ]),
      );

  Widget _buildAdjustmentField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required Color color,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: ktTextGray500,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ktBorderWhite10),
          ),
          child: Row(children: [
            Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Icon(icon, color: color, size: 14)),
            Expanded(
                child: TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
              ],
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: ktTextWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace'),
              decoration: const InputDecoration(
                hintText: '0.00',
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
            )),
          ]),
        ),
      ]);

  Widget _buildRemarksInput() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? ktCardBg.withValues(alpha: 0.6) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ktWhite.withValues(alpha: 0.1)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(KtStrings.remarksAddress,
              style: TextStyle(
                  color: ktTextGray500,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: ktBlack.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ktBorderWhite10),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                  padding: EdgeInsets.only(left: 12, top: 14),
                  child: Icon(Icons.comment, color: ktPrimary, size: 18)),
              Expanded(
                  child: TextField(
                controller: _remarksController,
                maxLines: 3,
                style: const TextStyle(
                    color: ktTextGray400, fontSize: 14, height: 1.5),
                decoration: const InputDecoration(
                  hintText: KtStrings.enterRemarks,
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              )),
            ]),
          ),
        ]),
      );

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? ktBgDark.withValues(alpha: 0.9) : Colors.white,
        border: Border(top: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? ktBorderWhite10 : Colors.black12)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: _clearInputs,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ktBorderWhite5),
              ),
              child: const Icon(Icons.delete_outline, color: ktTextGray400, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => _saveMilkData('draft'),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: ktTextGray500.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.edit_note, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Draft', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => _saveMilkData('completed'),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF3B82F6)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bulk UI Widgets (Inline inside MilkScreen) ────────────────────────────
  Widget _buildBulkDateRangeSelector() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? ktCardBg : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ktPanelBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('BULK DATE RANGE',
                  style: TextStyle(
                      color: ktTextGray500,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 18,
                    width: 18,
                    child: Checkbox(
                      value: _showOnlyMissingData,
                      onChanged: (val) {
                        setState(() {
                          _showOnlyMissingData = val ?? true;
                        });
                      },
                      activeColor: ktPrimary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: ktEmerald.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('${_filteredBulkRows.length} / $_bulkDaysCount Days',
                        style: const TextStyle(
                            color: ktEmerald, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ktTextWhite,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  side: const BorderSide(color: ktBorderWhite10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _pickBulkStartDate,
                icon: const Icon(Icons.calendar_today, size: 14, color: ktPrimary),
                label: Text('From: ${_fmtDDMMMYYYY(_bulkStartDate)}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ktTextWhite,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  side: const BorderSide(color: ktBorderWhite10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _pickBulkEndDate,
                icon: const Icon(Icons.calendar_today, size: 14, color: ktPrimary),
                label: Text('To: ${_fmtDDMMMYYYY(_bulkEndDate)}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ]),
      );

  Widget _buildBulkRowItemCard(BulkRowItem item, int index) {
    final dateStr = _fmtDDMMMYYYY(item.date);
    final hasRecord = _existingDates.contains(dateStr);
    final weekday = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][item.date.weekday % 7];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Alternating row background colors for all records equally
    final rowBg = index % 2 == 0
        ? (isDark ? const Color(0xFF111827) : Colors.white)
        : (isDark ? const Color(0xFF1F2937) : Colors.grey.shade50);

    // Dark green bottom line if saved, dark orange otherwise
    final borderColor = hasRecord ? const Color(0xFF047857) : const Color(0xFFC2410C);

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: rowBg,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          bottom: BorderSide(
            color: borderColor,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Polished Date icon box (07 / Wed)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: hasRecord ? ktEmerald.withValues(alpha: 0.25) : ktPrimary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${item.date.day.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: hasRecord ? ktEmerald : ktTextWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  weekday,
                  style: TextStyle(
                    color: hasRecord ? ktEmerald : ktTextGray400,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),

          // 2. Compact single-line M & E inputs + Remarks (2 lines) below
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Morning Input (Single line compact)
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ktBorderWhite10),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 8, right: 4),
                              child: Icon(Icons.wb_sunny_rounded, color: ktOrange500, size: 13),
                            ),
                            Expanded(
                              child: TextField(
                                controller: item.morningController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: TextStyle(
                                  color: hasRecord ? ktEmerald : ktTextWhite,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                ),
                                decoration: const InputDecoration(
                                  hintText: '0.0',
                                  hintStyle: TextStyle(color: ktTextGray500, fontSize: 10),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Evening Input (Single line compact)
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ktBorderWhite10),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 8, right: 4),
                              child: Icon(Icons.nightlight_round, color: ktGray200, size: 13),
                            ),
                            Expanded(
                              child: TextField(
                                controller: item.eveningController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: TextStyle(
                                  color: hasRecord ? ktEmerald : ktTextWhite,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                ),
                                decoration: const InputDecoration(
                                  hintText: '0.0',
                                  hintStyle: TextStyle(color: ktTextGray500, fontSize: 10),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                // Remarks (2 lines high)
                Container(
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ktBorderWhite10),
                  ),
                  child: TextField(
                    controller: item.remarksController,
                    maxLines: 2,
                    style: const TextStyle(color: ktTextWhite, fontSize: 12, height: 1.2),
                    decoration: const InputDecoration(
                      hintText: 'Remarks (optional)',
                      hintStyle: TextStyle(color: ktTextGray500, fontSize: 12),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // 3. Polished Save icon button
          GestureDetector(
            onTap: () => _saveSingleBulkRow(item),
            child: Container(
              width: 30,
              height: 30,
              child: const Icon(Icons.save_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? ktBgDark.withValues(alpha: 0.9) : Colors.white,
        border: Border(top: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? ktBorderWhite10 : Colors.black12)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: _initBulkRows,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ktBorderWhite5),
              ),
              child: const Icon(Icons.refresh, color: ktTextGray400, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: _saveAllBulkRows,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF3B82F6)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Save Bulk',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoader() => Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(
              width: 48,
              height: 48,
              child:
                  CircularProgressIndicator(color: ktPrimary, strokeWidth: 3)),
          const SizedBox(height: 16),
          Text(_loadingText,
              style: const TextStyle(
                  color: ktTextWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
        ])),
      );
}
