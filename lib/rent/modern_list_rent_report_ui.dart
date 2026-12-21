import 'package:flutter/material.dart';
import '../core_constants.dart';
import '../core_ui_utils.dart';
import '../core_utils.dart';
import 'rent_monthly_summary.dart';
import 'rent_models.dart';

class ModernListRentReportUI extends StatelessWidget {
  final List<RentMonthlySummary> summaries;
  final List<RentRecord> records;
  final Function(RentRecord) onRowTap;
  final String Function(Object?, {int decimals}) formatCurrency;

  const ModernListRentReportUI({
    super.key,
    required this.summaries,
    required this.records,
    required this.onRowTap,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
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

          for (final record in summary.records) {
            if (currentIndex == index) {
              final date = ktParseDate(record.date) ?? getIndiaTime();
              final dateLabel = '${ktFormatDate(date)} (${record.side})';
              final sideColor = record.side == 'Kalyan' ? ktPrimary : ktSecondary;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KtMilkReportCard(
                  dateTitle: dateLabel,
                  leftTitle: 'Rent & Paid',
                  leftTitleColor: sideColor,
                  leftQtyLabel: 'Rent',
                  leftQtyValue: formatCurrency(record.rentAmount),
                  leftRateLabel: 'Paid',
                  leftRateValue: formatCurrency(record.paidAmount),
                  leftAmtLabel: 'Total',
                  leftAmtValue: formatCurrency(record.totalPaid),
                  rightTitle: 'Bills & Adjust',
                  rightTitleColor: ktAmber,
                  rightQtyLabel: 'Power',
                  rightQtyValue: formatCurrency(record.powerBill),
                  rightRateLabel: 'Water',
                  rightRateValue: formatCurrency(record.waterBill),
                  rightAmtLabel: 'Bal/Adj',
                  rightAmtValue: formatCurrency(record.balanceAmount),
                  onTap: () => onRowTap(record),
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
        color: isDark ? ktCardBg : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ktBorderWhite10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(monthKey.toUpperCase(), style: TextStyle(color: isDark ? ktWhite : Colors.black87, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2)),
          const Icon(Icons.calendar_month, color: ktPrimary, size: 16),
        ],
      ),
    );
  }
}
