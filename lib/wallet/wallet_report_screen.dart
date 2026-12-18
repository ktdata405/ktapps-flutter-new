import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'wallet_models.dart';
import 'wallet_service.dart';
import 'wallet_constants.dart';
import 'wallet_detail_screen.dart';
import '../core_ui_utils.dart';

class WalletReportScreen extends StatefulWidget {
  const WalletReportScreen({super.key});

  @override
  State<WalletReportScreen> createState() => _WalletReportScreenState();
}

class _WalletReportScreenState extends State<WalletReportScreen> {
  final WalletService _service = WalletService();
  List<WalletRecord> _allEntries = [];
  List<WalletRecord> _filteredEntries = [];
  bool _loading = false;

  String _searchQuery = '';
  String _ownerFilter = '';
  String _typeFilter = 'credential';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    final entries = await _service.fetchEntries();
    setState(() {
      _allEntries = entries;
      _applyFilters();
      _loading = false;
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredEntries = _allEntries.where((e) {
        final matchesSearch = _searchQuery.isEmpty ||
            e.owner.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (e.idNumber ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (e.cardNumber ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (e.credUsername ?? '').toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesOwner = _ownerFilter.isEmpty || e.owner == _ownerFilter;
        final matchesType = _typeFilter.isEmpty || e.type == _typeFilter;
        return matchesSearch && matchesOwner && matchesType;
      }).toList();
      _filteredEntries.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wallet',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          // Name / Owner Filter Dropdown on the right side of the Title bar (MSI style)
          PopupMenuButton<String>(
            tooltip: 'Filter by Owner',
            initialValue: _ownerFilter,
            onSelected: (val) {
              setState(() {
                _ownerFilter = val == 'All Names' ? '' : val;
                _applyFilters();
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All Names', child: Text('All Names')),
              for (final owner in walletOwners)
                PopupMenuItem(value: owner, child: Text(owner)),
            ],
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isDark ? const Color(0xFF334155) : const Color(0xFFEFF6FF),
                border: Border.all(
                  color: isDark ? const Color(0xFF475569) : const Color(0xFFBFDBFE),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _ownerFilter.isEmpty ? 'All Names' : _ownerFilter,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1E40AF),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 14,
                    color: isDark ? Colors.white70 : const Color(0xFF1E40AF),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Home',
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            icon: Icon(
              Icons.home_rounded,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          IconButton(
            tooltip: 'Add record',
            onPressed: () => Navigator.pushNamed(context, '/wallet'),
            icon: Icon(
              Icons.add_rounded,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : Colors.white,
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) {
                      setState(() => _searchQuery = v);
                      _applyFilters();
                    },
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search bank, ID, card, owner...',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black45,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: isDark ? Colors.white54 : Colors.black45,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRecordTypeFilters(),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchData,
                child: _loading && _allEntries.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredEntries.isEmpty
                        ? _buildEmptyState()
                        : _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordTypeFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            'Credentials',
            _typeFilter == 'credential',
            () => setState(() {
              _typeFilter = _typeFilter == 'credential' ? '' : 'credential';
              _applyFilters();
            }),
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            'IDs',
            _typeFilter == 'id_card',
            () => setState(() {
              _typeFilter = _typeFilter == 'id_card' ? '' : 'id_card';
              _applyFilters();
            }),
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            'Cards',
            _typeFilter == 'card',
            () => setState(() {
              _typeFilter = _typeFilter == 'card' ? '' : 'card';
              _applyFilters();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool active, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? (isDark ? Colors.indigoAccent : const Color(0xFF2563EB))
              : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? (isDark ? Colors.indigoAccent : const Color(0xFF2563EB))
                : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active
                ? Colors.white
                : (isDark ? Colors.white70 : const Color(0xFF475569)),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_outlined, size: 64, color: isDark ? Colors.white38 : Colors.black38),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'No wallet records found' : 'No matching results',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Group filtered entries by owner (Name category)
    final Map<String, List<WalletRecord>> grouped = {};
    for (final entry in _filteredEntries) {
      final owner = entry.owner.isNotEmpty ? entry.owner : 'Unassigned';
      grouped.putIfAbsent(owner, () => []).add(entry);
    }

    // Sort owners (putting Kalyan first if present)
    final ownersList = grouped.keys.toList()..sort((a, b) {
      if (a == 'Kalyan') return -1;
      if (b == 'Kalyan') return 1;
      return a.compareTo(b);
    });

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ownersList.length,
      itemBuilder: (context, groupIndex) {
        final owner = ownersList[groupIndex];
        final records = grouped[owner]!;

        // Chunk records into pairs of 2 for 2-records-per-line layout
        final List<List<WalletRecord>> pairs = [];
        for (int i = 0; i < records.length; i += 2) {
          final chunk = <WalletRecord>[records[i]];
          if (i + 1 < records.length) {
            chunk.add(records[i + 1]);
          }
          pairs.add(chunk);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name Category Header with theme-based highlight and divider
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.indigoAccent.withValues(alpha: 0.2) : const Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Colors.indigoAccent.withValues(alpha: 0.4) : const Color(0xFFBFDBFE),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            owner.isNotEmpty ? owner[0].toUpperCase() : '?',
                            style: TextStyle(
                              color: isDark ? Colors.cyanAccent : const Color(0xFF2563EB),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        owner,
                        style: TextStyle(
                          color: isDark ? Colors.cyanAccent : const Color(0xFF1E40AF),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.indigoAccent.withValues(alpha: 0.15) : const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${records.length} records',
                          style: TextStyle(
                            color: isDark ? Colors.cyanAccent : const Color(0xFF1D4ED8),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Divider(
                    height: 1,
                    thickness: 1.2,
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            // Records pairs under this Name Category (2 records in a single line)
            ...pairs.map((pair) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildRecordItemCard(
                        entry: pair[0],
                        index: records.indexOf(pair[0]),
                        onDelete: () => _confirmDelete(pair[0]),
                      ),
                    ),
                    if (pair.length > 1) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildRecordItemCard(
                          entry: pair[1],
                          index: records.indexOf(pair[1]),
                          onDelete: () => _confirmDelete(pair[1]),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(width: 10),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _buildRecordItemCard({
    required WalletRecord entry,
    required int index,
    required VoidCallback onDelete,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = entry.title.toLowerCase();

    // Zebra striping alternating background colors with high contrast
    Color bgColor = isDark
        ? (index % 2 == 0 ? const Color(0xFF1E293B) : const Color(0xFF0F172A))
        : (index % 2 == 0 ? Colors.white : const Color(0xFFF8FAFC));
    Color borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    if (t.contains('aadhaar')) {
      bgColor = isDark ? const Color(0xFF27272A) : const Color(0xFFFFFBEB);
      borderColor = isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A);
    } else if (t.contains('pan')) {
      bgColor = isDark ? const Color(0xFF172554) : const Color(0xFFEFF6FF);
      borderColor = isDark ? const Color(0xFF1E3A8A) : const Color(0xFFBFDBFE);
    } else if (t.contains('hdfc')) {
      bgColor = isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2);
      borderColor = isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFECACA);
    } else if (t.contains('sbi')) {
      bgColor = isDark ? const Color(0xFF082F49) : const Color(0xFFF0F9FF);
      borderColor = isDark ? const Color(0xFF0369A1) : const Color(0xFFBAE6FD);
    }

    final detailText = entry.type == 'id_card'
        ? (entry.idNumber ?? '')
        : entry.type == 'card'
            ? (entry.cardNumber ?? '')
            : ('Cust ID: ${entry.credUsername ?? ''}');

    final subDetailText = entry.type == 'credential'
        ? ('Channel: ${entry.credChannel ?? 'Both'}')
        : '';

    final copyVal = entry.type == 'id_card'
        ? (entry.idNumber ?? '')
        : entry.type == 'card'
            ? (entry.cardNumber ?? '')
            : (entry.credLoginPassword ?? '');

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WalletDetailScreen(entry: entry),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 86, // Fixed height for all record boxes
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            _getRecordIcon(entry),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Line 1: Title (Bank Name)
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Line 2: Cust ID
                  Text(
                    detailText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? Colors.cyanAccent : const Color(0xFF2563EB),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subDetailText.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    // Line 3: Channel info under Cust ID
                    Text(
                      subDetailText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            // Right side: Edit (top), Copy (middle) and Delete (bottom) icons stacked vertically
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: IconButton(
                    tooltip: 'Edit',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _showEditDialog(entry),
                    icon: Icon(Icons.edit_outlined, size: 14, color: isDark ? Colors.white70 : const Color(0xFF1E293B)),
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: IconButton(
                    tooltip: 'Copy',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _copyToClipboard(copyVal),
                    icon: Icon(Icons.copy_rounded, size: 14, color: isDark ? Colors.white70 : const Color(0xFF1E293B)),
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: IconButton(
                    tooltip: 'Delete',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 14, color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _getRecordIcon(WalletRecord entry) {
    if (entry.type == 'credential') {
      final initial = entry.owner.isNotEmpty ? entry.owner[0].toUpperCase() : 'K';
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.cyanAccent.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.5)),
        ),
        child: Center(
          child: Text(
            initial,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }
    final t = entry.title.toLowerCase();
    if (t.contains('aadhaar')) {
      return Container(
        width: 42,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.fingerprint_rounded, color: Color(0xFFDC2626), size: 16),
            SizedBox(height: 1),
            Text(
              'AADHAAR',
              style: TextStyle(color: Color(0xFFDC2626), fontSize: 6, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      );
    }
    if (t.contains('pan')) {
      return Container(
        width: 42,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.person_rounded, color: Color(0xFF1E40AF), size: 16),
            SizedBox(height: 1),
            Text(
              'PAN',
              style: TextStyle(color: Color(0xFF1E40AF), fontSize: 7, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      );
    }
    return Container(
      width: 42,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Center(
        child: Icon(
          entry.type == 'card' ? Icons.credit_card_rounded : Icons.badge_rounded,
          color: const Color(0xFF475569),
          size: 18,
        ),
      ),
    );
  }

  Future<void> _copyToClipboard(String val) async {
    if (val.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: val));
    if (!mounted) return;
    ktShowCustomToast(context, 'Copied to clipboard');
  }

  Future<void> _confirmDelete(WalletRecord entry) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.redAccent.withValues(alpha: 0.12),
                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
              ),
              child: const Center(
                child: Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 28),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Delete Record?',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to delete "${entry.title}"? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white70 : const Color(0xFF475569),
                      side: BorderSide(color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirm == true) {
      setState(() => _loading = true);
      await _service.deleteEntry(entry.id);
      _fetchData();
    }
  }

  Future<void> _showEditDialog(WalletRecord entry) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bankNameCtrl = TextEditingController(text: entry.credBankName ?? entry.title);
    final usernameCtrl = TextEditingController(text: entry.credUsername ?? '');
    final passwordCtrl = TextEditingController(text: entry.credLoginPassword ?? '');
    final tPassCtrl = TextEditingController(text: entry.credTPassOrPin ?? '');
    final appLoginPinCtrl = TextEditingController(text: entry.credAppLoginPin ?? '');
    final appTPinCtrl = TextEditingController(text: entry.credAppTPin ?? '');
    final cardPinCtrl = TextEditingController(text: entry.credCardPin ?? '');
    String channel = entry.credChannel ?? 'Both';
    String status = entry.credStatus ?? 'Active';

    final idTypeCtrl = TextEditingController(text: entry.idType ?? entry.title);
    final idNumberCtrl = TextEditingController(text: entry.idNumber ?? '');
    final idNameCtrl = TextEditingController(text: entry.idName ?? '');
    final validFromCtrl = TextEditingController(text: entry.validFrom ?? '');
    final validToCtrl = TextEditingController(text: entry.validTo ?? '');

    final cardLabelCtrl = TextEditingController(text: entry.cardLabel ?? entry.title);
    final cardNumberCtrl = TextEditingController(text: entry.cardNumber ?? '');
    final cardExpiryCtrl = TextEditingController(text: entry.cardExpiry ?? '');
    final cardCvvCtrl = TextEditingController(text: entry.cardCvv ?? '');
    final cardHolderCtrl = TextEditingController(text: entry.cardHolder ?? '');

    String owner = entry.owner;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          title: Text(
            'Edit Record (${entry.type.toUpperCase()})',
            style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: walletOwners.contains(owner) ? owner : walletOwners.first,
                    decoration: const InputDecoration(labelText: 'Wallet Owner / Folder', border: OutlineInputBorder()),
                    items: walletOwners.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                    onChanged: (v) => setDialogState(() => owner = v!),
                  ),
                  const SizedBox(height: 12),

                  if (entry.type == 'credential') ...[
                    TextField(
                      controller: bankNameCtrl,
                      decoration: const InputDecoration(labelText: 'Bank / Portal Name', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: usernameCtrl,
                      decoration: const InputDecoration(labelText: 'Username / Cust ID', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordCtrl,
                      decoration: const InputDecoration(labelText: 'Login Password', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: tPassCtrl,
                      decoration: const InputDecoration(labelText: 'Transaction Password / PIN', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: appLoginPinCtrl,
                      decoration: const InputDecoration(labelText: 'App Login PIN', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: appTPinCtrl,
                      decoration: const InputDecoration(labelText: 'App T-PIN', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cardPinCtrl,
                      decoration: const InputDecoration(labelText: 'Card ATM PIN', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: ['Both', 'App', 'Web'].contains(channel) ? channel : 'Both',
                      decoration: const InputDecoration(labelText: 'Channel', border: OutlineInputBorder()),
                      items: ['Both', 'App', 'Web'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setDialogState(() => channel = v!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: ['Active', 'Inactive', 'Blocked'].contains(status) ? status : 'Active',
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: ['Active', 'Inactive', 'Blocked'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (v) => setDialogState(() => status = v!),
                    ),
                  ] else if (entry.type == 'id_card') ...[
                    DropdownButtonFormField<String>(
                      value: walletIdTypes.contains(idTypeCtrl.text) ? idTypeCtrl.text : walletIdTypes.first,
                      decoration: const InputDecoration(labelText: 'ID Type', border: OutlineInputBorder()),
                      items: walletIdTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (v) => setDialogState(() => idTypeCtrl.text = v!),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: idNumberCtrl,
                      decoration: const InputDecoration(labelText: 'ID Number', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: idNameCtrl,
                      decoration: const InputDecoration(labelText: 'Name on ID', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: validFromCtrl,
                      decoration: const InputDecoration(labelText: 'Valid From (e.g. 2020)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: validToCtrl,
                      decoration: const InputDecoration(labelText: 'Valid To (e.g. Lifetime / 2030)', border: OutlineInputBorder()),
                    ),
                  ] else if (entry.type == 'card') ...[
                    TextField(
                      controller: cardLabelCtrl,
                      decoration: const InputDecoration(labelText: 'Card Label / Bank', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cardNumberCtrl,
                      decoration: const InputDecoration(labelText: 'Card Number', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cardExpiryCtrl,
                      decoration: const InputDecoration(labelText: 'Expiry (MM/YY)', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cardCvvCtrl,
                      decoration: const InputDecoration(labelText: 'CVV', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cardHolderCtrl,
                      decoration: const InputDecoration(labelText: 'Card Holder Name', border: OutlineInputBorder()),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      setState(() => _loading = true);
      Map<String, dynamic> payload = {
        'id': entry.id,
        'owner': owner,
        'type': entry.type,
        'savedAt': entry.savedAt,
      };

      if (entry.type == 'credential') {
        payload['credBankName'] = bankNameCtrl.text;
        payload['title'] = bankNameCtrl.text;
        payload['credUsername'] = usernameCtrl.text;
        payload['credLoginPassword'] = passwordCtrl.text;
        payload['credTPassOrPin'] = tPassCtrl.text;
        payload['credAppLoginPin'] = appLoginPinCtrl.text;
        payload['credAppTPin'] = appTPinCtrl.text;
        payload['credCardPin'] = cardPinCtrl.text;
        payload['credChannel'] = channel;
        payload['acStatus'] = status;
      } else if (entry.type == 'id_card') {
        payload['idType'] = idTypeCtrl.text;
        payload['title'] = idTypeCtrl.text;
        payload['idNumber'] = idNumberCtrl.text;
        payload['idName'] = idNameCtrl.text;
        payload['validFrom'] = validFromCtrl.text;
        payload['validTo'] = validToCtrl.text;
      } else if (entry.type == 'card') {
        payload['cardLabel'] = cardLabelCtrl.text;
        payload['title'] = cardLabelCtrl.text;
        payload['cardNumber'] = cardNumberCtrl.text;
        payload['cardExpiry'] = cardExpiryCtrl.text;
        payload['cardCvv'] = cardCvvCtrl.text;
        payload['cardHolder'] = cardHolderCtrl.text;
      }

      final success = await _service.updateEntry(payload);
      if (!mounted) return;
      if (success) {
        ktShowCustomToast(context, 'Record updated successfully!');
        _fetchData();
      } else {
        setState(() => _loading = false);
        ktShowCustomToast(context, 'Failed to update record.');
      }
    }
  }
}
