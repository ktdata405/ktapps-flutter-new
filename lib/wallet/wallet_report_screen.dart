import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'wallet_models.dart';
import 'wallet_service.dart';
import 'wallet_constants.dart';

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
  bool _isGridView = false;

  String _searchQuery = '';
  String _ownerFilter = '';
  String _typeFilter = '';
  String _idTypeFilter = '';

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
            (e.cardNumber ?? '').toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesOwner = _ownerFilter.isEmpty || e.owner == _ownerFilter;
        final matchesType = _typeFilter.isEmpty || e.type == _typeFilter;
        final matchesIdType = _idTypeFilter.isEmpty || (e.idType == _idTypeFilter || e.title.toLowerCase().contains(_idTypeFilter.toLowerCase()));
        return matchesSearch && matchesOwner && matchesType && matchesIdType;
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wallet Report',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            Text(
              'Protected records',
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle view',
            onPressed: () => setState(() => _isGridView = !_isGridView),
            icon: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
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
          const SizedBox(width: 8),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownFilter(
                          _ownerFilter.isEmpty ? 'All Owners' : _ownerFilter,
                          _ownerFilter,
                          ['All Owners', ...walletOwners],
                          (v) => setState(() {
                            _ownerFilter = v == 'All Owners' ? '' : (v ?? '');
                            _applyFilters();
                          }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdownFilter(
                          _idTypeFilter.isEmpty ? 'All ID Types' : _idTypeFilter,
                          _idTypeFilter,
                          ['All ID Types', ...walletIdTypes],
                          (v) => setState(() {
                            _idTypeFilter = v == 'All ID Types' ? '' : (v ?? '');
                            _applyFilters();
                          }),
                        ),
                      ),
                    ],
                  ),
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
            'All Types',
            _typeFilter.isEmpty,
            () => setState(() {
              _typeFilter = '';
              _applyFilters();
            }),
          ),
          const SizedBox(width: 8),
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

  Widget _buildDropdownFilter(
    String displayVal,
    String actualVal,
    List<String> opts,
    ValueChanged<String?> onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: actualVal.isEmpty ? opts[0] : actualVal,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          items: opts.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: onChanged,
        ),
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
    if (_isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        itemCount: _filteredEntries.length,
        itemBuilder: (context, i) => _WalletCard(
          entry: _filteredEntries[i],
          onDelete: () => _confirmDelete(_filteredEntries[i]),
        ),
      );
    } else {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredEntries.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildRecordItemCard(
            entry: _filteredEntries[i],
            onDelete: () => _confirmDelete(_filteredEntries[i]),
          ),
        ),
      );
    }
  }

  Widget _buildRecordItemCard({
    required WalletRecord entry,
    required VoidCallback onDelete,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = entry.title.toLowerCase();

    Color bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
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

    final subtitle = entry.type == 'id_card'
        ? '${(entry.idName != null && entry.idName!.isNotEmpty) ? entry.idName : entry.owner} • ${entry.idNumber ?? ''}'
        : entry.type == 'card'
            ? '${entry.cardHolder ?? entry.owner} • ${entry.cardNumber ?? ''}'
            : 'User: ${entry.credUsername ?? ''} | Pass: ${entry.credLoginPassword ?? ''}';

    final copyVal = entry.type == 'id_card'
        ? (entry.idNumber ?? '')
        : entry.type == 'card'
            ? (entry.cardNumber ?? '')
            : (entry.credLoginPassword ?? '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _copyToClipboard(copyVal),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy_rounded, size: 13, color: isDark ? Colors.white : const Color(0xFF1E293B)),
                  const SizedBox(width: 4),
                  Text(
                    'Copy',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: isDark ? Colors.white70 : const Color(0xFF475569), size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onSelected: (val) {
              if (val == 'delete') onDelete();
              if (val == 'copy') _copyToClipboard(copyVal);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'copy', child: Text('Copy details')),
              const PopupMenuItem(value: 'delete', child: Text('Delete record', style: TextStyle(color: Colors.red))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _getRecordIcon(WalletRecord entry) {
    final t = entry.title.toLowerCase();
    if (t.contains('aadhaar')) {
      return Container(
        width: 52,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.fingerprint_rounded, color: Color(0xFFDC2626), size: 20),
            SizedBox(height: 1),
            Text(
              'AADHAAR',
              style: TextStyle(color: Color(0xFFDC2626), fontSize: 7, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      );
    }
    if (t.contains('pan')) {
      return Container(
        width: 52,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.person_rounded, color: Color(0xFF1E40AF), size: 18),
            SizedBox(height: 1),
            Text(
              'PAN',
              style: TextStyle(color: Color(0xFF1E40AF), fontSize: 8, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      );
    }
    return Container(
      width: 52,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Center(
        child: Icon(
          entry.type == 'credential' ? Icons.key_rounded : entry.type == 'card' ? Icons.credit_card_rounded : Icons.badge_rounded,
          color: const Color(0xFF475569),
          size: 20,
        ),
      ),
    );
  }

  Future<void> _copyToClipboard(String val) async {
    if (val.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: val));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Copied to clipboard'),
          duration: Duration(seconds: 1),
        ),
      );
  }

  Future<void> _confirmDelete(WalletRecord entry) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        title: Text('Delete Entry', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        content: Text('Are you sure you want to delete ${entry.title}?', style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _loading = true);
      await _service.deleteEntry(entry.id);
      _fetchData();
    }
  }
}

class _WalletCard extends StatelessWidget {
  final WalletRecord entry;
  final VoidCallback onDelete;
  const _WalletCard({
    required this.entry,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.owner,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.redAccent),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              entry.title,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              entry.type == 'id_card' ? (entry.idNumber ?? '') : entry.type == 'card' ? (entry.cardNumber ?? '') : (entry.credUsername ?? ''),
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
