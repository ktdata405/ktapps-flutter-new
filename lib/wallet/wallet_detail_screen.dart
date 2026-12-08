import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'wallet_models.dart';
import '../core_utils.dart';
import '../core_ui_utils.dart';

class WalletDetailScreen extends StatelessWidget {
  final WalletRecord entry;

  const WalletDetailScreen({super.key, required this.entry});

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
    await Clipboard.setData(ClipboardData(text: val));
    if (!context.mounted) return;
    ktShowCustomToast(context, '$label copied to clipboard');
  }

  Future<void> _copyAllDetails(BuildContext context) async {
    final sb = StringBuffer();
    sb.writeln('Title: ${entry.title}');
    sb.writeln('Owner: ${entry.owner}');
    sb.writeln('Type: ${entry.type}');
    if (entry.idNumber != null && entry.idNumber!.isNotEmpty) {
      sb.writeln('ID Number: ${entry.idNumber}');
      sb.writeln('Name on ID: ${entry.idName}');
      if (entry.validFrom != null) sb.writeln('Valid From: ${_formatAppDate(entry.validFrom)}');
      if (entry.validTo != null) sb.writeln('Valid To: ${_formatAppDate(entry.validTo)}');
    }
    if (entry.cardNumber != null && entry.cardNumber!.isNotEmpty) {
      sb.writeln('Card Number: ${entry.cardNumber}');
      sb.writeln('Card Holder: ${entry.cardHolder}');
      sb.writeln('Expiry: ${entry.cardExpiry}');
      sb.writeln('CVV: ${entry.cardCvv}');
    }
    if (entry.credUsername != null && entry.credUsername!.isNotEmpty) {
      sb.writeln('Username: ${entry.credUsername}');
      if (entry.credLoginPassword != null && entry.credLoginPassword!.isNotEmpty) {
        sb.writeln('Web Password: ${entry.credLoginPassword}');
      }
      if (entry.credTPassOrPin != null && entry.credTPassOrPin!.isNotEmpty) {
        sb.writeln('Web T-PIN / PIN: ${entry.credTPassOrPin}');
      }
      if (entry.credAppLoginPin != null && entry.credAppLoginPin!.isNotEmpty) {
        sb.writeln('App Login PIN: ${entry.credAppLoginPin}');
      }
      if (entry.credAppTPin != null && entry.credAppTPin!.isNotEmpty) {
        sb.writeln('App T-Pin: ${entry.credAppTPin}');
      }
      if (entry.credCardPin != null && entry.credCardPin!.isNotEmpty) {
        sb.writeln('Card PIN: ${entry.credCardPin}');
      }
      if (entry.credChannel != null && entry.credChannel!.isNotEmpty) {
        sb.writeln('Channel: ${entry.credChannel}');
      }
    }
    if (entry.textValue.isNotEmpty) {
      sb.writeln('Notes: ${entry.textValue}');
    }

    await Clipboard.setData(ClipboardData(text: sb.toString().trim()));
    if (!context.mounted) return;
    ktShowCustomToast(context, 'All details copied to clipboard');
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
          entry.title,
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
            onPressed: () => Navigator.pushNamed(context, '/wallet'),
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
    // ID Card Preview layout (resembling Aadhaar/PAN style card from image)
    if (entry.type == 'id_card') {
      final validFromStr = _formatAppDate(entry.validFrom);
      final validToStr = _formatAppDate(entry.validTo);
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
                    entry.title.toUpperCase(),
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
                        (entry.idName != null && entry.idName!.isNotEmpty) ? entry.idName! : entry.owner,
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
                        entry.idNumber ?? '•••• •••• ••••',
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
    if (entry.type == 'card') {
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
                  entry.title,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Icon(Icons.contactless_rounded, color: Colors.white, size: 28),
              ],
            ),
            Text(
              entry.cardNumber ?? '•••• •••• •••• ••••',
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
                    Text(entry.cardHolder ?? entry.owner, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('EXPIRES', style: TextStyle(color: Colors.white70, fontSize: 8)),
                    Text(entry.cardExpiry ?? 'MM/YY', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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
                entry.title,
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
            'Username: ${entry.credUsername ?? ''}',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 14),
          ),
          if (entry.credChannel != null && entry.credChannel!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Channel: ${entry.credChannel}',
              style: TextStyle(color: isDark ? Colors.cyanAccent : const Color(0xFF0E7490), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsList(BuildContext context, bool isDark) {
    final List<Map<String, String>> fields = [];

    if (entry.type == 'id_card') {
      fields.add({'label': 'ID Number', 'value': entry.idNumber ?? ''});
      fields.add({'label': 'Full Name', 'value': (entry.idName != null && entry.idName!.isNotEmpty) ? entry.idName! : entry.owner});
      if (entry.validFrom != null && entry.validFrom!.isNotEmpty) {
        fields.add({'label': 'Valid From', 'value': _formatAppDate(entry.validFrom)});
      }
      if (entry.validTo != null && entry.validTo!.isNotEmpty) {
        fields.add({'label': 'Valid To', 'value': _formatAppDate(entry.validTo)});
      }
      fields.add({'label': 'Owner / Folder', 'value': entry.owner});
    } else if (entry.type == 'card') {
      fields.add({'label': 'Card Number', 'value': entry.cardNumber ?? ''});
      fields.add({'label': 'Card Holder', 'value': entry.cardHolder ?? entry.owner});
      fields.add({'label': 'Expiry Date', 'value': entry.cardExpiry ?? ''});
      fields.add({'label': 'CVV', 'value': entry.cardCvv ?? ''});
      fields.add({'label': 'Label', 'value': entry.cardLabel ?? ''});
      fields.add({'label': 'Owner', 'value': entry.owner});
    } else {
      fields.add({'label': 'Username', 'value': entry.credUsername ?? ''});
      if (entry.credLoginPassword != null && entry.credLoginPassword!.isNotEmpty) {
        fields.add({'label': 'Web Login Password', 'value': entry.credLoginPassword!});
      }
      if (entry.credTPassOrPin != null && entry.credTPassOrPin!.isNotEmpty) {
        fields.add({'label': 'Web T-PIN / PIN', 'value': entry.credTPassOrPin!});
      }
      if (entry.credAppLoginPin != null && entry.credAppLoginPin!.isNotEmpty) {
        fields.add({'label': 'App Login PIN', 'value': entry.credAppLoginPin!});
      }
      if (entry.credAppTPin != null && entry.credAppTPin!.isNotEmpty) {
        fields.add({'label': 'App T-Pin', 'value': entry.credAppTPin!});
      }
      if (entry.credCardPin != null && entry.credCardPin!.isNotEmpty) {
        fields.add({'label': 'Card PIN', 'value': entry.credCardPin!});
      }
      if (entry.credChannel != null && entry.credChannel!.isNotEmpty) {
        fields.add({'label': 'Channel', 'value': entry.credChannel!});
      }
      if (entry.credStatus != null && entry.credStatus!.isNotEmpty) {
        fields.add({'label': 'Status', 'value': entry.credStatus!});
      }
      fields.add({'label': 'Owner', 'value': entry.owner});
    }

    if (entry.textValue.isNotEmpty) {
      fields.add({'label': 'Notes', 'value': entry.textValue});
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
