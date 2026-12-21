import 'package:flutter/material.dart';
import '../core_constants.dart';
import 'rent_monthly_summary.dart';

class ModernMonthlyRentReportUI extends StatefulWidget {
  final List<RentMonthlySummary> summaries;
  final Function(RentMonthlySummary) onMonthTap;
  final String Function(Object?, {int decimals}) formatCurrency;

  const ModernMonthlyRentReportUI({
    super.key,
    required this.summaries,
    required this.onMonthTap,
    required this.formatCurrency,
  });

  @override
  State<ModernMonthlyRentReportUI> createState() => _ModernMonthlyRentReportUIState();
}

class _ModernMonthlyRentReportUIState extends State<ModernMonthlyRentReportUI> {
  // 0 = Copilot Split, 1 = CRED Neo-Card, 2 = Receipt / Ledger
  int _designSystemIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.summaries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Text(
            'No monthly records available',
            style: TextStyle(
              color: ktTextGray400,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final totalMonthsCount = widget.summaries.length;
    final grandTotalPaid = widget.summaries.fold<double>(0.0, (sum, m) => sum + m.totalPaid);
    final grandTotalBalance = widget.summaries.fold<double>(0.0, (sum, m) => sum + m.balanceAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Horizontally Scrollable Design Systems Selector Bar (Copilot Split, CRED, Receipt)
        _buildDesignSystemSelector(),
        const SizedBox(height: 18),

        // Breakdown Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$totalMonthsCount (Months) -> Total Paid -> ${widget.formatCurrency(grandTotalPaid)} -> Balance: ${widget.formatCurrency(grandTotalBalance)}',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Render active Design System view
        if (_designSystemIndex == 0)
          _buildCopilotSplitView()
        else if (_designSystemIndex == 1)
          _buildCredNeoCardView()
        else
          _buildReceiptLedgerView(),
      ],
    );
  }

  Widget _buildDesignSystemSelector() {
    const systems = ['Copilot Split', 'CRED Neo-Card', 'Receipt / Ledger'];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF334155), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: List.generate(systems.length, (index) {
                  final isSelected = _designSystemIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _designSystemIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Text(
                        systems[index],
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF94A3B8),
                          fontWeight:
                              isSelected ? FontWeight.w900 : FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 0. COPILOT SPLIT VIEW
  // ===========================================================================
  Widget _buildCopilotSplitView() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.summaries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final summary = widget.summaries[index];
        final parts = summary.monthKey.split(' ');
        final monthName = parts.isNotEmpty ? parts[0] : summary.monthKey;
        final yearStr = parts.length > 1 ? parts[1] : '';

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF14171D),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF262B36), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => widget.onMonthTap(summary),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  monthName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  yearStr,
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E2430),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFF2D3546),
                                ),
                              ),
                              child: Text(
                                '${summary.count} ${summary.count == 1 ? 'ENTRY' : 'ENTRIES'}',
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'TOTAL PAID',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.formatCurrency(summary.totalPaid),
                              style: const TextStyle(
                                color: Color(0xFF34D399),
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'monospace',
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCopilotFlowBar(summary),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E1015),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF202530)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _copilotMicroStat(
                              'Rent',
                              widget.formatCurrency(summary.rentAmount),
                              const Color(0xFF6366F1),
                            ),
                          ),
                          _verticalHairline(),
                          Expanded(
                            child: _copilotMicroStat(
                              'Power',
                              widget.formatCurrency(summary.powerBill),
                              const Color(0xFFFBBF24),
                            ),
                          ),
                          _verticalHairline(),
                          Expanded(
                            child: _copilotMicroStat(
                              'Water',
                              widget.formatCurrency(summary.waterBill),
                              const Color(0xFF60A5FA),
                            ),
                          ),
                          _verticalHairline(),
                          Expanded(
                            child: _copilotMicroStat(
                              'Balance',
                              widget.formatCurrency(summary.balanceAmount),
                              const Color(0xFFFB7185),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCopilotFlowBar(RentMonthlySummary summary) {
    final rent = summary.rentAmount.abs();
    final power = summary.powerBill.abs();
    final water = summary.waterBill.abs();
    final bal = summary.balanceAmount.abs();
    final sum = (rent + power + water + bal) <= 0 ? 1.0 : (rent + power + water + bal);

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            if (rent > 0)
              Expanded(
                flex: ((rent / sum) * 1000).round().clamp(20, 1000),
                child: Container(color: const Color(0xFF6366F1)),
              ),
            if (power > 0)
              Expanded(
                flex: ((power / sum) * 1000).round().clamp(20, 1000),
                child: Container(color: const Color(0xFFFBBF24)),
              ),
            if (water > 0)
              Expanded(
                flex: ((water / sum) * 1000).round().clamp(20, 1000),
                child: Container(color: const Color(0xFF60A5FA)),
              ),
            if (bal > 0)
              Expanded(
                flex: ((bal / sum) * 1000).round().clamp(20, 1000),
                child: Container(color: const Color(0xFFFB7185)),
              ),
            if (rent == 0 && power == 0 && water == 0 && bal == 0)
              Expanded(child: Container(color: const Color(0xFF262B36))),
          ],
        ),
      ),
    );
  }

  Widget _copilotMicroStat(String label, String value, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value.replaceAll('₹', ''),
              style: TextStyle(
                color: value.startsWith('-')
                    ? const Color(0xFFF87171)
                    : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalHairline() {
    return Container(
      width: 1,
      height: 26,
      color: const Color(0xFF202530),
    );
  }

  // ===========================================================================
  // 1. CRED NEO-CARD VIEW
  // ===========================================================================
  Widget _buildCredNeoCardView() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.summaries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final summary = widget.summaries[index];
        final parts = summary.monthKey.split(' ');
        final monthName = parts.isNotEmpty ? parts[0] : summary.monthKey;
        final yearStr = parts.length > 1 ? parts[1] : '';

        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1A1D), Color(0xFF0E0E10)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF2E2E34), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.7),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => widget.onMonthTap(summary),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${monthName.toUpperCase()} $yearStr',
                              style: const TextStyle(
                                color: Color(0xFFA1A1AA),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.formatCurrency(summary.totalPaid),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'monospace',
                                letterSpacing: -0.8,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            '${summary.count}',
                            style: const TextStyle(
                              color: Color(0xFF09090B),
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _credVaultCell(
                            'RENT',
                            widget.formatCurrency(summary.rentAmount),
                            const Color(0xFF6366F1),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _credVaultCell(
                            'PAID',
                            widget.formatCurrency(summary.paidAmount),
                            const Color(0xFF34D399),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _credVaultCell(
                            'POWER / WATER',
                            widget.formatCurrency(summary.powerBill + summary.waterBill),
                            const Color(0xFFFBBF24),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _credVaultCell(
                            'BALANCE',
                            widget.formatCurrency(summary.balanceAmount),
                            const Color(0xFFFB7185),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _credVaultCell(String label, String val, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF09090B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accentColor.withValues(alpha: 0.9),
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              val,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 2. RECEIPT / LEDGER VIEW
  // ===========================================================================
  Widget _buildReceiptLedgerView() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.summaries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final summary = widget.summaries[index];
        final parts = summary.monthKey.split(' ');
        final monthName = parts.isNotEmpty ? parts[0] : summary.monthKey;
        final yearStr = parts.length > 1 ? parts[1] : '';

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAF8F5),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE7E2D9), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => widget.onMonthTap(summary),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$monthName $yearStr',
                              style: const TextStyle(
                                color: Color(0xFF1C1917),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Rent Statement • ${summary.count} ${summary.count == 1 ? 'record' : 'records'}',
                              style: const TextStyle(
                                color: Color(0xFF78716C),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: const Text(
                            'VERIFIED',
                            style: TextStyle(
                              color: Color(0xFF047857),
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _receiptDashedDivider(),
                    const SizedBox(height: 14),
                    _receiptLineItem(
                      'Rent Amount',
                      widget.formatCurrency(summary.rentAmount),
                      const Color(0xFF1C1917),
                    ),
                    const SizedBox(height: 10),
                    _receiptLineItem(
                      'Rent Paid',
                      widget.formatCurrency(summary.paidAmount),
                      const Color(0xFF059669),
                    ),
                    const SizedBox(height: 10),
                    _receiptLineItem(
                      'Power Bill',
                      widget.formatCurrency(summary.powerBill),
                      const Color(0xFFD97706),
                    ),
                    const SizedBox(height: 10),
                    _receiptLineItem(
                      'Water Bill',
                      widget.formatCurrency(summary.waterBill),
                      const Color(0xFF2563EB),
                    ),
                    const SizedBox(height: 10),
                    _receiptLineItem(
                      'Balance',
                      widget.formatCurrency(summary.balanceAmount),
                      const Color(0xFFDC2626),
                    ),
                    const SizedBox(height: 14),
                    _receiptDashedDivider(),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOTAL PAID',
                          style: TextStyle(
                            color: Color(0xFF44403C),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          widget.formatCurrency(summary.totalPaid),
                          style: const TextStyle(
                            color: Color(0xFF059669),
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _receiptLineItem(String label, String val, Color valueColor) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF57534E),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dotCount = (constraints.maxWidth / 5).floor().clamp(3, 40);
                return Text(
                  '.' * dotCount,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: const TextStyle(
                    color: Color(0xFFD6D3D1),
                    fontSize: 11,
                    letterSpacing: 1.5,
                  ),
                );
              },
            ),
          ),
        ),
        Text(
          val,
          style: TextStyle(
            color: valueColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _receiptDashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        final dashCount = (constraints.maxWidth / (2 * dashWidth)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return const SizedBox(
              width: dashWidth,
              height: 1.2,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Color(0xFFD6D3D1)),
              ),
            );
          }),
        );
      },
    );
  }
}
