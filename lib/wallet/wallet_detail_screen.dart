import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'wallet_models.dart';
import 'wallet_service.dart';
import 'wallet_constants.dart';
import '../core_utils.dart';
import '../core_ui_utils.dart';

class WalletDetailScreen extends StatefulWidget {
  final WalletRecord entry;

  const WalletDetailScreen({super.key, required this.entry});

  @override
  State<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends State<WalletDetailScreen> {
  late WalletRecord _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  String _formatAppDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '';
    final parsed = ktParseDate(rawDate);
    if (parsed != null) {
      return ktFormatDateForSheet(parsed); // e.g. 22/Sep/2026
    }
    return rawDate;
  }

  Future<void> _copyToClipboard(BuildContext context, String val, String label) async {
    if (val.isEmpty) return;
    final finalVal = label.toLowerCase().contains('id') ? cleanIdNumber(val) : val;
    await Clipboard.setData(ClipboardData(text: finalVal));
    if (!context.mounted) return;
    ktShowCustomToast(context, '$label copied to clipboard');
  }

  Future<void> _copyAllDetails(BuildContext context) async {
    final sb = StringBuffer();
    sb.writeln('Title: ${_entry.title}');
    sb.writeln('Owner: ${_entry.owner}');
    sb.writeln('Type: ${_entry.type}');
    if (_entry.idNumber != null && _entry.idNumber!.isNotEmpty) {
      sb.writeln('ID Number: ${cleanIdNumber(_entry.idNumber)}');
      sb.writeln('Name on ID: ${_entry.idName}');
      if (_entry.validFrom != null) sb.writeln('Valid From: ${_formatAppDate(_entry.validFrom)}');
      if (_entry.validTo != null) sb.writeln('Valid To: ${_formatAppDate(_entry.validTo)}');
    }
    if (_entry.cardNumber != null && _entry.cardNumber!.isNotEmpty) {
      sb.writeln('Card Number: ${_entry.cardNumber}');
      sb.writeln('Card Holder: ${_entry.cardHolder}');
      sb.writeln('Expiry: ${_entry.cardExpiry}');
      sb.writeln('CVV: ${_entry.cardCvv}');
    }
    if (_entry.credUsername != null && _entry.credUsername!.isNotEmpty) {
      sb.writeln('Username: ${_entry.credUsername}');
      if (_entry.credLoginPassword != null && _entry.credLoginPassword!.isNotEmpty) {
        sb.writeln('Web Password: ${_entry.credLoginPassword}');
      }
      if (_entry.credTPassOrPin != null && _entry.credTPassOrPin!.isNotEmpty) {
        sb.writeln('Web T-PIN / PIN: ${_entry.credTPassOrPin}');
      }
      if (_entry.credAppLoginPin != null && _entry.credAppLoginPin!.isNotEmpty) {
        sb.writeln('App Login PIN: ${_entry.credAppLoginPin}');
      }
      if (_entry.credAppTPin != null && _entry.credAppTPin!.isNotEmpty) {
        sb.writeln('App T-Pin: ${_entry.credAppTPin}');
      }
      if (_entry.credCardPin != null && _entry.credCardPin!.isNotEmpty) {
        sb.writeln('Card PIN: ${_entry.credCardPin}');
      }
      if (_entry.credChannel != null && _entry.credChannel!.isNotEmpty) {
        sb.writeln('Channel: ${_entry.credChannel}');
      }
    }
    if (_entry.textValue.isNotEmpty) {
      sb.writeln('Notes: ${_entry.textValue}');
    }

    await Clipboard.setData(ClipboardData(text: sb.toString().trim()));
    if (!context.mounted) return;
    ktShowCustomToast(context, 'All details copied to clipboard');
  }

  Future<void> _showEditBottomSheet(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bankNameCtrl = TextEditingController(text: _entry.credBankName ?? _entry.title);
    final usernameCtrl = TextEditingController(text: _entry.credUsername ?? '');
    final passwordCtrl = TextEditingController(text: _entry.credLoginPassword ?? '');
    final tPassCtrl = TextEditingController(text: _entry.credTPassOrPin ?? '');
    final appLoginPinCtrl = TextEditingController(text: _entry.credAppLoginPin ?? '');
    final appTPinCtrl = TextEditingController(text: _entry.credAppTPin ?? '');
    final cardPinCtrl = TextEditingController(text: _entry.credCardPin ?? '');
    String channel = _entry.credChannel ?? 'Both';
    String status = _entry.credStatus ?? 'Active';

    final idTypeCtrl = TextEditingController(text: _entry.idType ?? _entry.title);
    final idNumberCtrl = TextEditingController(text: _entry.idNumber ?? '');
    final idNameCtrl = TextEditingController(text: _entry.idName ?? '');
    final validFromCtrl = TextEditingController(text: _entry.validFrom ?? '');
    final validToCtrl = TextEditingController(text: _entry.validTo ?? '');

    final cardLabelCtrl = TextEditingController(text: _entry.cardLabel ?? _entry.title);
    final cardNumberCtrl = TextEditingController(text: _entry.cardNumber ?? '');
    final cardExpiryCtrl = TextEditingController(text: _entry.cardExpiry ?? '');
    final cardCvvCtrl = TextEditingController(text: _entry.cardCvv ?? '');
    final cardHolderCtrl = TextEditingController(text: _entry.cardHolder ?? '');

    String owner = _entry.owner;
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setBottomSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Edit Record (${_entry.type.toUpperCase()})',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: walletOwners.contains(owner) ? owner : walletOwners.first,
                  decoration: const InputDecoration(labelText: 'Wallet Owner / Folder', border: OutlineInputBorder()),
                  items: walletOwners.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                  onChanged: saving ? null : (v) => setBottomSheetState(() => owner = v!),
                ),
                const SizedBox(height: 12),

                if (_entry.type == 'credential') ...[
                  TextField(
                    controller: bankNameCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Bank / Portal Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usernameCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Username / Cust ID', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Login Password', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tPassCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Transaction Password / PIN', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: appLoginPinCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'App Login PIN', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: appTPinCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'App T-PIN', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardPinCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Card ATM PIN', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: ['Both', 'App', 'Web'].contains(channel) ? channel : 'Both',
                    decoration: const InputDecoration(labelText: 'Channel', border: OutlineInputBorder()),
                    items: ['Both', 'App', 'Web'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: saving ? null : (v) => setBottomSheetState(() => channel = v!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: ['Active', 'Inactive', 'Blocked'].contains(status) ? status : 'Active',
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: ['Active', 'Inactive', 'Blocked'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: saving ? null : (v) => setBottomSheetState(() => status = v!),
                  ),
                ] else if (_entry.type == 'id_card') ...[
                  DropdownButtonFormField<String>(
                    value: walletIdTypes.contains(idTypeCtrl.text) ? idTypeCtrl.text : walletIdTypes.first,
                    decoration: const InputDecoration(labelText: 'ID Type', border: OutlineInputBorder()),
                    items: walletIdTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: saving ? null : (v) => setBottomSheetState(() => idTypeCtrl.text = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: idNumberCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'ID Number', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: idNameCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Name on ID', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: validFromCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Valid From (e.g. 2020)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: validToCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Valid To (e.g. Lifetime / 2030)', border: OutlineInputBorder()),
                  ),
                ] else if (_entry.type == 'card') ...[
                  TextField(
                    controller: cardLabelCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Card Label / Bank', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardNumberCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Card Number', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardExpiryCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Expiry (MM/YY)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardCvvCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'CVV', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cardHolderCtrl,
                    enabled: !saving,
                    decoration: const InputDecoration(labelText: 'Card Holder Name', border: OutlineInputBorder()),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: saving ? null : () async {
                    setBottomSheetState(() => saving = true);
                    Map<String, dynamic> payload = {
                      'id': _entry.id,
                      'owner': owner,
                      'type': _entry.type,
                      'savedAt': _entry.savedAt,
                    };

                    if (_entry.type == 'credential') {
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
                    } else if (_entry.type == 'id_card') {
                      payload['idType'] = idTypeCtrl.text;
                      payload['title'] = idTypeCtrl.text;
                      payload['idNumber'] = idNumberCtrl.text;
                      payload['idName'] = idNameCtrl.text;
                      payload['validFrom'] = validFromCtrl.text;
                      payload['validTo'] = validToCtrl.text;
                    } else if (_entry.type == 'card') {
                      payload['cardLabel'] = cardLabelCtrl.text;
                      payload['title'] = cardLabelCtrl.text;
                      payload['cardNumber'] = cardNumberCtrl.text;
                      payload['cardExpiry'] = cardExpiryCtrl.text;
                      payload['cardCvv'] = cardCvvCtrl.text;
                      payload['cardHolder'] = cardHolderCtrl.text;
                    }

                    final success = await WalletService().updateEntry(payload);
                    if (!context.mounted) return;
                    if (success) {
                      Navigator.pop(context);
                      ktShowCustomToast(context, 'Record updated successfully!');
                      setState(() {
                        _entry = WalletRecord.fromJson(payload);
                      });
                    } else {
                      setBottomSheetState(() => saving = false);
                      ktShowCustomToast(context, 'Failed to update record.');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _entry.title,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: Icon(Icons.share_outlined, color: isDark ? Colors.white70 : Colors.black87),
            onPressed: () => _copyAllDetails(context),
          ),
          IconButton(
            tooltip: 'Download',
            icon: Icon(Icons.download_rounded, color: isDark ? Colors.white70 : Colors.black87),
            onPressed: () => _copyAllDetails(context),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: Icon(Icons.edit_outlined, color: isDark ? Colors.white70 : Colors.black87),
            onPressed: () => _showEditBottomSheet(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCardPreview(context, isDark),
              const SizedBox(height: 20),
              _buildDetailsList(context, isDark),
              const SizedBox(height: 30),
              _buildBottomActions(context, isDark),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardPreview(BuildContext context, bool isDark) {
    // ID Card Preview layout
    if (_entry.type == 'id_card') {
      final validFromStr = _formatAppDate(_entry.validFrom);
      final validToStr = _formatAppDate(_entry.validTo);
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'भारत सरकार',
                      style: TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Government of India',
                      style: TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Text(
                    _entry.title.toUpperCase(),
                    style: const TextStyle(color: Color(0xFFD97706), fontSize: 10, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: Color(0xFFE2E8F0)),
            Row(
              children: [
                Container(
                  width: 70,
                  height: 85,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.person_rounded, size: 48, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (_entry.idName != null && _entry.idName!.isNotEmpty) ? _entry.idName! : _entry.owner,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (validFromStr.isNotEmpty || validToStr.isNotEmpty)
                        Text(
                          'Validity: $validFromStr - $validToStr',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        (_entry.idNumber != null && _entry.idNumber!.isNotEmpty)
                            ? formatIdNumber(_entry.idNumber)
                            : '•••• •••• ••••',
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Payment Card Preview layout
    if (_entry.type == 'card') {
      return Container(
        height: 180,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4338CA).withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _entry.title,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Icon(Icons.contactless_rounded, color: Colors.white, size: 28),
              ],
            ),
            Text(
              _entry.cardNumber ?? '•••• •••• •••• ••••',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CARD HOLDER', style: TextStyle(color: Colors.white70, fontSize: 8)),
                    Text(_entry.cardHolder ?? _entry.owner, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('EXPIRES', style: TextStyle(color: Colors.white70, fontSize: 8)),
                    Text(_entry.cardExpiry ?? 'MM/YY', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Credential / Bank preview layout
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.key_rounded, color: Colors.indigoAccent, size: 28),
              const SizedBox(width: 12),
              Text(
                _entry.title,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Username: ${_entry.credUsername ?? ''}',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 14),
          ),
          if (_entry.credChannel != null && _entry.credChannel!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Channel: ${_entry.credChannel}',
              style: TextStyle(color: isDark ? Colors.cyanAccent : const Color(0xFF0E7490), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsList(BuildContext context, bool isDark) {
    final List<Map<String, String>> fields = [];

    if (_entry.type == 'id_card') {
      fields.add({'label': 'ID Number', 'value': formatIdNumber(_entry.idNumber)});
      fields.add({'label': 'Full Name', 'value': (_entry.idName != null && _entry.idName!.isNotEmpty) ? _entry.idName! : _entry.owner});
      if (_entry.validFrom != null && _entry.validFrom!.isNotEmpty) {
        fields.add({'label': 'Valid From', 'value': _formatAppDate(_entry.validFrom)});
      }
      if (_entry.validTo != null && _entry.validTo!.isNotEmpty) {
        fields.add({'label': 'Valid To', 'value': _formatAppDate(_entry.validTo)});
      }
      fields.add({'label': 'Owner / Folder', 'value': _entry.owner});
    } else if (_entry.type == 'card') {
      fields.add({'label': 'Card Number', 'value': _entry.cardNumber ?? ''});
      fields.add({'label': 'Card Holder', 'value': _entry.cardHolder ?? _entry.owner});
      fields.add({'label': 'Expiry Date', 'value': _entry.cardExpiry ?? ''});
      fields.add({'label': 'CVV', 'value': _entry.cardCvv ?? ''});
      fields.add({'label': 'Label', 'value': _entry.cardLabel ?? ''});
      fields.add({'label': 'Owner', 'value': _entry.owner});
    } else {
      fields.add({'label': 'Username', 'value': _entry.credUsername ?? ''});
      if (_entry.credLoginPassword != null && _entry.credLoginPassword!.isNotEmpty) {
        fields.add({'label': 'Web Login Password', 'value': _entry.credLoginPassword!});
      }
      if (_entry.credTPassOrPin != null && _entry.credTPassOrPin!.isNotEmpty) {
        fields.add({'label': 'Web T-PIN / PIN', 'value': _entry.credTPassOrPin!});
      }
      if (_entry.credAppLoginPin != null && _entry.credAppLoginPin!.isNotEmpty) {
        fields.add({'label': 'App Login PIN', 'value': _entry.credAppLoginPin!});
      }
      if (_entry.credAppTPin != null && _entry.credAppTPin!.isNotEmpty) {
        fields.add({'label': 'App T-Pin', 'value': _entry.credAppTPin!});
      }
      if (_entry.credCardPin != null && _entry.credCardPin!.isNotEmpty) {
        fields.add({'label': 'Card PIN', 'value': _entry.credCardPin!});
      }
      if (_entry.credChannel != null && _entry.credChannel!.isNotEmpty) {
        fields.add({'label': 'Channel', 'value': _entry.credChannel!});
      }
      if (_entry.credStatus != null && _entry.credStatus!.isNotEmpty) {
        fields.add({'label': 'Status', 'value': _entry.credStatus!});
      }
      fields.add({'label': 'Owner', 'value': _entry.owner});
    }

    if (_entry.textValue.isNotEmpty) {
      fields.add({'label': 'Notes', 'value': _entry.textValue});
    }

    return Column(
      children: fields.map((f) => _buildDetailRow(context, isDark, f['label']!, f['value']!)).toList(),
    );
  }

  Widget _buildDetailRow(BuildContext context, bool isDark, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getIconForLabel(label),
              size: 20,
              color: isDark ? Colors.indigoAccent : const Color(0xFF4338CA),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Copy $label',
            onPressed: () => _copyToClipboard(context, value, label),
            icon: Icon(
              Icons.copy_rounded,
              size: 20,
              color: isDark ? Colors.white70 : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('number') || l.contains('card')) return Icons.credit_card_rounded;
    if (l.contains('name') || l.contains('holder') || l.contains('user')) return Icons.person_outline_rounded;
    if (l.contains('date') || l.contains('valid') || l.contains('expiry')) return Icons.calendar_today_rounded;
    if (l.contains('password') || l.contains('pin') || l.contains('cvv')) return Icons.lock_outline_rounded;
    if (l.contains('notes')) return Icons.notes_rounded;
    return Icons.badge_outlined;
  }

  Widget _buildBottomActions(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _copyAllDetails(context),
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy All Details', style: TextStyle(fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _copyAllDetails(context),
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text('Share', style: TextStyle(fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
              side: BorderSide(color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }
}
