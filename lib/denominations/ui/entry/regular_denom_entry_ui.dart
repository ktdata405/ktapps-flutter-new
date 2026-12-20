import 'package:flutter/material.dart';

class RegularDenomEntryUI extends StatelessWidget {
  final List<int> notes;
  final List<int> coins;
  final Map<int, TextEditingController> qtyCtrls;
  final int? focusedIndex;
  final Function(int) onRowTap;
  final double grandTotal;
  final String amountInWords;

  const RegularDenomEntryUI({
    super.key,
    required this.notes,
    required this.coins,
    required this.qtyCtrls,
    required this.focusedIndex,
    required this.onRowTap,
    required this.grandTotal,
    required this.amountInWords,
  });

  String _fmt(double val) {
    return val.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  int _toInt(String s) => int.tryParse(s.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final allDenoms = [...notes, ...coins];

    Widget buildRow(int value, int idx) {
      final ctrl = qtyCtrls[value]!;
      final qty = _toInt(ctrl.text);
      final rowTotal = qty * value;
      final isCoin = idx >= notes.length;
      final isFocused = focusedIndex == idx;
      final active = qty > 0;

      return GestureDetector(
        onTap: () => onRowTap(idx),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isFocused
                ? primary.withValues(alpha: 0.12)
                : (isDark ? const Color(0xFF0E1627) : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isFocused
                  ? primary
                  : (active
                      ? primary.withValues(alpha: 0.6)
                      : (isDark ? Colors.white.withValues(alpha: 0.12) : Colors.grey.shade300)),
              width: isFocused ? 2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 38,
                decoration: BoxDecoration(
                  color: isCoin ? const Color(0xFFD97706) : const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$value',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '×',
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                width: 76,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isFocused
                        ? primary
                        : (isDark ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade300),
                    width: isFocused ? 2 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$qty',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '=',
                  style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              Text(
                'Rs. ${_fmt(rowTotal.toDouble())}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: active ? primary : (isDark ? Colors.white70 : Colors.black54),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...allDenoms.asMap().entries.map((e) => buildRow(e.value, e.key)),
        const SizedBox(height: 16),
      ],
    );
  }
}
