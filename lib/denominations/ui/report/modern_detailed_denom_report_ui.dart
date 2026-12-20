import 'package:flutter/material.dart';
import '../../../core_constants.dart';
import '../../../core_utils.dart';
import 'denominations_report_screen.dart';

class ModernDetailedDenomReportUI extends StatelessWidget {
  final List<DenomMonthlySummary> summaries;
  final Function(Map<String, dynamic>) onRowTap;
  final String Function(Object?, {int decimals}) formatCurrency;

  const ModernDetailedDenomReportUI({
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
                    style: const TextStyle(
                      color: ktWhite,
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

  Widget _buildGridItems(BuildContext context, List<Map<String, dynamic>> items) {
    final cards = items.asMap().entries.map((e) => _reportCard(context, e.value, e.key)).toList();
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

  Widget _reportCard(BuildContext context, Map<String, dynamic> row, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 650;
    final dateRaw = row['Date']?.toString() ?? '-';
    final date = ktParseDate(dateRaw);
    final dateLabel = date == null ? dateRaw : ktFormatDate(date);

    final total = formatCurrency(row['Total']);

    final colors = [
      {'label': const Color(0xFF60A5FA), 'amount': const Color(0xFF34D399)}, // Blue & Emerald
      {'label': const Color(0xFFFBBF24), 'amount': const Color(0xFFF472B6)}, // Amber & Pink
      {'label': const Color(0xFFA78BFA), 'amount': const Color(0xFF818CF8)}, // Violet & Indigo
      {'label': const Color(0xFFFB7185), 'amount': const Color(0xFF2DD4BF)}, // Rose & Teal
    ];
    final colorPair = colors[index % colors.length];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? ktCardBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ktPanelBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onRowTap(row),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateLabel,
                style: TextStyle(
                  color: colorPair['label'],
                  fontSize: isMobile ? 11 : 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: isMobile ? 6 : 8),
              Text(
                total,
                style: TextStyle(
                  color: colorPair['amount'],
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                ),
              ),
              SizedBox(height: isMobile ? 6 : 8),
              Text(
                isMobile ? 'TOTAL' : 'OFFERINGS',
                style: TextStyle(
                  color: const Color(0xFF7D8799),
                  fontSize: isMobile ? 8 : 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: isMobile ? 0.5 : 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
