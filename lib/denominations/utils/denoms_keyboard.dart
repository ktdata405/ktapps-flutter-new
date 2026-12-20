import 'package:flutter/material.dart';
import '../../core_constants.dart';

class DenomsKeyboard extends StatelessWidget {
  final String currentDenom;
  final String currentCount;
  final VoidCallback onUp;
  final VoidCallback onDown;
  final ValueChanged<String> onKeyPress;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final ValueChanged<int> onIncrement;
  final VoidCallback onDone;

  const DenomsKeyboard({
    super.key,
    required this.currentDenom,
    required this.currentCount,
    required this.onUp,
    required this.onDown,
    required this.onKeyPress,
    required this.onClear,
    required this.onBackspace,
    required this.onIncrement,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? ktCardBg : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
        border: const Border(top: BorderSide(color: ktBorderWhite10)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row: Top Arrow [Tight space] ₹200 [Tight space] Down Arrow
          Row(
            children: [
              const SizedBox(width: 4),
              IconButton(
                onPressed: onUp,
                icon: Icon(Icons.arrow_upward, color: isDark ? ktTextWhite : Colors.black87, size: 20),
                tooltip: 'Previous field (Up)',
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '₹$currentDenom',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: onDown,
                icon: Icon(Icons.arrow_downward, color: isDark ? ktTextWhite : Colors.black87, size: 20),
                tooltip: 'Next field (Down)',
              ),
              const Spacer(),
              Text(
                'Count: $currentCount',
                style: const TextStyle(
                  color: ktTextGray400,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onDone,
                icon: const Icon(Icons.close, color: ktTextGray400),
                tooltip: 'Close Keyboard',
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Number Pad
          _buildRow(['1', '2', '3'], isDark),
          const SizedBox(height: 10),
          _buildRow(['4', '5', '6'], isDark),
          const SizedBox(height: 10),
          _buildRow(['7', '8', '9'], isDark),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildKey('C',
                  color: ktRose.withValues(alpha: 0.15),
                  textColor: ktRose,
                  flex: 1,
                  isDark: isDark,
                  onTap: onClear),
              const SizedBox(width: 10),
              _buildKey('0', isDark: isDark, flex: 1, onTap: () => onKeyPress('0')),
              const SizedBox(width: 10),
              _buildKey('backspace',
                  icon: Icons.backspace_outlined,
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04),
                  flex: 1,
                  isDark: isDark,
                  onTap: onBackspace),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> keys, bool isDark) {
    return Row(
      children: keys
          .expand((k) => [
                _buildKey(k, isDark: isDark, flex: 1, onTap: () => onKeyPress(k)),
                if (k != keys.last) const SizedBox(width: 10),
              ])
          .toList(),
    );
  }

  Widget _buildKey(String label,
      {IconData? icon,
      Color? color,
      Color? textColor,
      bool isDark = true,
      int flex = 1,
      required VoidCallback onTap}) {
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: color ?? (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ktBorderWhite10),
          ),
          child: Center(
            child: icon != null
                ? Icon(Icons.backspace_outlined, color: isDark ? ktTextWhite : Colors.black87)
                : Text(
                    label,
                    style: TextStyle(
                      color: textColor ?? (isDark ? ktTextWhite : Colors.black87),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
