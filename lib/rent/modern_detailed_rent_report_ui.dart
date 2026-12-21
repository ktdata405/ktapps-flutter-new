import 'package:flutter/material.dart';
import '../core_constants.dart';
import '../core_utils.dart';
import 'rent_monthly_summary.dart';
import 'rent_models.dart';

class ModernDetailedRentReportUI extends StatelessWidget {
  final List<RentMonthlySummary> summaries;
  final Function(RentRecord) onRowTap;
  final String Function(Object?, {int decimals}) formatCurrency;

  const ModernDetailedRentReportUI({
    super.key,
    required this.summaries,
    required this.onRowTap,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (summaries.isEmpty) {
      return const Center(child: Text('No transactions found', style: TextStyle(color: ktTextGray400)));
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: summaries.map((summary) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 18,
                    decoration: BoxDecoration(
                      color: ktPrimary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    summary.monthKey.toUpperCase(),
                    style: TextStyle(
                      color: isDark ? ktWhite : Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: ktPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${summary.count}',
                      style: const TextStyle(color: ktPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildGridItems(context, summary.records),
            const SizedBox(height: 20),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildGridItems(BuildContext context, List<RentRecord> items) {
    final cards = items.asMap().entries.map((e) => _reportCard(context, e.value)).toList();
    return _buildTwoItemGrid(cards);
  }

  Widget _buildTwoItemGrid(List<Widget> children) {
    final List<Widget> rows = [];
    for (int i = 0; i < children.length; i += 2) {
      final child1 = children[i];
      final child2 = (i + 1 < children.length) ? children[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: child1),
              const SizedBox(width: 14),
              Expanded(
                child: child2 ?? const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _reportCard(BuildContext context, RentRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final date = ktParseDate(record.date) ?? getIndiaTime();
    final sideColor = record.side == 'Kalyan' ? ktPrimary : ktSecondary;

    return GestureDetector(
      onTap: () => onRowTap(record),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? ktCardBg : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ktBorderWhite10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(record.side, style: TextStyle(color: sideColor, fontWeight: FontWeight.bold, fontSize: 12)),
                Text(ktFormatDate(date), style: const TextStyle(color: ktTextGray500, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 8),
            Text(formatCurrency(record.totalPaid), style: const TextStyle(color: ktEmerald, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 4),
            Text('Rent: ${formatCurrency(record.rentAmount)}', style: TextStyle(color: isDark ? ktTextGray400 : Colors.black54, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
