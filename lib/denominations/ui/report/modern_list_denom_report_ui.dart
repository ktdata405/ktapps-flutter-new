import 'package:flutter/material.dart';
import '../../../core_constants.dart';
import '../../../core_ui_utils.dart';
import '../../../core_utils.dart';
import 'denominations_report_screen.dart';

class ModernListDenomReportUI extends StatelessWidget {
  final List<DenomMonthlySummary> summaries;
  final List<Map<String, dynamic>> rows;
  final Function(Map<String, dynamic>) onRowTap;
  final String Function(Object?, {int decimals}) formatCurrency;

  const ModernListDenomReportUI({
    super.key,
    required this.summaries,
    required this.rows,
    required this.onRowTap,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Text('No records found', style: TextStyle(color: ktTextGray400, fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: summaries.fold<int>(0, (sum, m) => sum + 1 + m.records.length),
      itemBuilder: (context, index) {
        int currentIndex = 0;
        for (final summary in summaries) {
          if (currentIndex == index) {
            return Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: _buildMonthSeparator(summary.monthKey, isDark),
            );
          }
          currentIndex++;

          for (final row in summary.records) {
            if (currentIndex == index) {
              final dateRaw = row['Date']?.toString() ?? '-';
              final date = ktParseDate(dateRaw);
              final dateLabel = date == null ? dateRaw : ktFormatDate(date);

              final total = formatCurrency(row['Total']);
              final weekExp = formatCurrency(row['Week Expenses']);
              final atm = formatCurrency(row['ATM Withdrawal']);
              final adjust = formatCurrency(row['Adjust Amount']);
              final acPaidVal = double.tryParse('${row['A/C Paid'] ?? 0}') ?? 0;
              final acPaidColor = acPaidVal < 0 ? const Color(0xFF991B1B) : ktEmerald;
              final acPaid = formatCurrency(row['A/C Paid']);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KtMilkReportCard(
                  dateTitle: dateLabel,
                  leftTitle: 'Offering',
                  leftTitleColor: ktEmerald,
                  leftQtyLabel: 'Total',
                  leftQtyValue: total,
                  leftRateLabel: 'Week Exp',
                  leftRateValue: weekExp,
                  leftAmtLabel: 'ATM',
                  leftAmtValue: atm,
                  rightTitle: 'Effective Amounts',
                  rightTitleColor: ktAmber,
                  rightQtyLabel: 'A/C Paid / InBox',
                  rightQtyValue: acPaid,
                  rightQtyColor: acPaidColor,
                  indicatorColor: acPaidColor,
                  rightRateLabel: 'Adjust',
                  rightRateValue: adjust,
                  rightAmtLabel: 'Total',
                  rightAmtValue: total,
                  onTap: () => onRowTap(row),
                ),
              );
            }
            currentIndex++;
          }
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildMonthSeparator(String monthKey, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF312E81), const Color(0xFF4338CA), const Color(0xFF6366F1)]
              : [const Color(0xFF1E40AF), const Color(0xFF2563EB), const Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.calendar_month_rounded, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Text(
            monthKey.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'MONTH',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
