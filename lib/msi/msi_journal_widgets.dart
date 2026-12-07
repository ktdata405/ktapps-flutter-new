part of 'msi_report_screen.dart';

class _JournalMargin extends StatelessWidget {
  const _JournalMargin({
    required this.totalAmount,
    required this.projectedTotalAmount,
    required this.currency,
    required this.market,
    required this.government,
    required this.marketProjected,
    required this.governmentProjected,
    required this.visible,
    required this.onToggle,
    required this.onViewMore,
    this.range,
  });
  final double totalAmount, projectedTotalAmount;
  final String Function(num) currency;
  final String market, government, marketProjected, governmentProjected;
  final String? range;
  final bool visible;
  final VoidCallback onToggle;
  final VoidCallback onViewMore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final motionDuration =
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 720);
    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned(
              right: -22,
              top: 42,
              child: Icon(
                Icons.stacked_line_chart_rounded,
                size: 132,
                color: foreground.withValues(alpha: .055),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: scheme.primary, width: 4),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ALL-TIME SUMMARY',
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(
                            color: foreground.withValues(alpha: .7),
                            letterSpacing: 1.45,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onToggle,
                        tooltip:
                            visible
                                ? 'Hide summary totals'
                                : 'Show summary totals',
                        color: foreground,
                        icon: Icon(
                          visible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ],
                  ),
                  Semantics(
                    label: visible ? null : 'Total hidden',
                    excludeSemantics: !visible,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child:
                          visible
                              ? TweenAnimationBuilder<double>(
                                key: ValueKey(totalAmount),
                                tween: Tween(begin: 0, end: totalAmount),
                                duration: motionDuration,
                                curve: Curves.easeOutCubic,
                                builder:
                                    (context, amount, _) => FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        currency(amount.round()),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineMedium?.copyWith(
                                          fontFamily: 'Georgia',
                                          fontFamilyFallback: const ['serif'],
                                          fontWeight: FontWeight.w600,
                                          color: foreground,
                                        ),
                                      ),
                                    ),
                              )
                              : Text(
                                '••••',
                                key: const ValueKey('hidden-total'),
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium?.copyWith(
                                  fontFamily: 'Georgia',
                                  fontFamilyFallback: const ['serif'],
                                  fontWeight: FontWeight.w600,
                                  color: foreground,
                                ),
                              ),
                    ),
                  ),
                  Text(
                    'Total contributed',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: foreground.withValues(alpha: .72),
                    ),
                  ),
                  if (visible) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Projected: ${currency(projectedTotalAmount.round())}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: ktEmerald,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      height: 20,
                      color: foreground.withValues(alpha: .2),
                    ),
                    _AmountLine(
                      'Funds & stocks',
                      market,
                      foreground: foreground,
                    ),
                    _AmountLine(
                      'Govt. schemes',
                      government,
                      foreground: foreground,
                    ),
                    Divider(
                      height: 16,
                      color: foreground.withOpacity(0.15),
                    ),
                    _AmountLine(
                      'Funds & stocks (Proj.)',
                      marketProjected,
                      foreground: ktEmerald,
                    ),
                    _AmountLine(
                      'Govt. schemes (Proj.)',
                      governmentProjected,
                      foreground: ktEmerald,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: foreground,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: onViewMore,
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                        ),
                        label: const Text(
                          'View More',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (range != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: foreground.withValues(alpha: .66),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            range!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: foreground.withValues(alpha: .72),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountLine extends StatelessWidget {
  const _AmountLine(
    this.label,
    this.amount, {
    this.bold = false,
    this.foreground,
  });
  final String label, amount;
  final bool bold;
  final Color? foreground;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Text(
          label,
          style: TextStyle(
            color: foreground,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

class _ContributionMix extends StatelessWidget {
  const _ContributionMix({
    required this.values,
    required this.colors,
    required this.currency,
  });

  final List<MapEntry<String, double>> values;
  final List<Color> colors;
  final String Function(num, {bool symbol, bool compact}) currency;

  @override
  Widget build(BuildContext context) {
    final total = values.fold<double>(0, (sum, entry) => sum + entry.value);
    final active = [
      for (var i = 0; i < values.length; i++)
        if (values[i].value > 0) (entry: values[i], color: colors[i]),
    ];
    if (total == 0) {
      return Text(
        'No contributions recorded for this period.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    final motionDuration =
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 560);
    final mixKey = active.map((item) => item.entry.value).join(',');
    return Semantics(
      label:
          'Contribution mix: ${active.map((item) => '${item.entry.key}, ${currency(item.entry.value)}, '
          '${NumberFormat('0.#%').format(item.entry.value / total)}').join('; ')}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: JournalKicker('Contribution mix')),
                Text(
                  currency(total),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(mixKey),
                  tween: Tween(begin: 0, end: 1),
                  duration: motionDuration,
                  curve: Curves.easeOutCubic,
                  builder:
                      (context, progress, _) => LayoutBuilder(
                        builder: (_, bounds) {
                          var left = 0.0;
                          final segments = <Widget>[];
                          for (final item in active) {
                            final width =
                                bounds.maxWidth *
                                item.entry.value /
                                total *
                                progress;
                            segments.add(
                              Positioned(
                                left: left,
                                width: width,
                                top: 0,
                                bottom: 0,
                                child: ColoredBox(color: item.color),
                              ),
                            );
                            left += width;
                          }
                          return Stack(children: segments);
                        },
                      ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 18,
              runSpacing: 12,
              children: [
                for (final item in active)
                  SizedBox(
                    width: 170,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                item.entry.key,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            Text(
                              NumberFormat(
                                '0.#%',
                              ).format(item.entry.value / total),
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 15, top: 3),
                          child: Text(
                            currency(item.entry.value),
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(
                              color:
                                  Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FundAmountLine extends StatelessWidget {
  const _FundAmountLine(
    this.label,
    this.amount,
    this.platformTotal,
    this.color,
    this.currency, {
    this.onTap,
  });

  final String label;
  final double amount;
  final double platformTotal;
  final Color color;
  final String Function(num, {bool symbol, bool compact}) currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final share = platformTotal > 0 ? amount / platformTotal : 0.0;
    final scheme = Theme.of(context).colorScheme;
    final motionDuration =
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 520);
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount > 0 ? currency(amount) : '—',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              key: ValueKey('$amount/$platformTotal'),
              tween: Tween(begin: 0, end: share),
              duration: motionDuration,
              curve: Curves.easeOutCubic,
              builder:
                  (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 4,
                    color: color,
                    backgroundColor: color.withValues(alpha: .14),
                  ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${NumberFormat('0.#%').format(share)} of platform',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: content,
      ),
    );
  }
}

class _PlatformLine extends StatelessWidget {
  const _PlatformLine({
    super.key,
    required this.platform,
    required this.tint,
    required this.total,
    required this.funds,
  });
  final _Platform platform;
  final Color tint;
  final String total;
  final List<Widget> funds;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tint.withValues(alpha: .14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(
              platform.icon,
              size: 20,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        title: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(
              platform.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              total,
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${platform.fields.length} tracked investments',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        children: funds,
      ),
      const Divider(height: 1),
    ],
  );
}

class _JournalNotice extends StatelessWidget {
  const _JournalNotice({
    required this.title,
    required this.message,
    required this.action,
    required this.onPressed,
  });
  final String title, message, action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      JournalHeading(title),
      const SizedBox(height: 8),
      Text(message),
      const SizedBox(height: 16),
      FilledButton.tonal(onPressed: onPressed, child: Text(action)),
    ],
  );
}

class _ItemEstimate {
  final String name;
  final double invested;
  final double projected;
  final double rate;
  _ItemEstimate(this.name, this.invested, this.projected, this.rate);
}

class _AllTimeProjectedMargin extends StatelessWidget {
  const _AllTimeProjectedMargin({
    required this.projectedTotal,
    required this.currency,
    required this.mutualFundsEst,
    required this.mfRate,
    required this.stockItems,
    required this.stockTotalText,
    required this.govtItems,
    required this.govtTotalText,
    required this.visible,
    required this.onToggle,
    required this.onConfigure,
    this.range,
  });
  final double projectedTotal;
  final String Function(num) currency;
  final String mutualFundsEst;
  final double mfRate;
  final List<_ItemEstimate> stockItems;
  final String stockTotalText;
  final List<_ItemEstimate> govtItems;
  final String govtTotalText;
  final bool visible;
  final VoidCallback onToggle;
  final VoidCallback onConfigure;
  final String? range;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onSecondaryContainer;
    final motionDuration =
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 720);
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned(
              right: -22,
              top: 42,
              child: Icon(
                Icons.trending_up_rounded,
                size: 132,
                color: foreground.withValues(alpha: .055),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: scheme.secondary, width: 4),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'ALL-TIME PROJECTED AMOUNT',
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(
                            color: foreground.withValues(alpha: .7),
                            letterSpacing: 1.45,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onConfigure,
                        tooltip: 'Configure XIRR %',
                        color: foreground,
                        icon: const Icon(Icons.tune_rounded, size: 18),
                      ),
                      IconButton(
                        onPressed: onToggle,
                        tooltip:
                            visible
                                ? 'Hide projected totals'
                                : 'Show projected totals',
                        color: foreground,
                        icon: Icon(
                          visible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ],
                  ),
                  Semantics(
                    label: visible ? null : 'Projected total hidden',
                    excludeSemantics: !visible,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child:
                          visible
                              ? TweenAnimationBuilder<double>(
                                key: ValueKey(projectedTotal),
                                tween: Tween(begin: 0, end: projectedTotal),
                                duration: motionDuration,
                                curve: Curves.easeOutCubic,
                                builder:
                                    (context, amount, _) => FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        currency(amount.round()),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineMedium?.copyWith(
                                          fontFamily: 'Georgia',
                                          fontFamilyFallback: const ['serif'],
                                          fontWeight: FontWeight.w600,
                                          color: foreground,
                                        ),
                                      ),
                                    ),
                              )
                              : Text(
                                '••••',
                                key: const ValueKey('hidden-alltime-projected'),
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium?.copyWith(
                                  fontFamily: 'Georgia',
                                  fontFamilyFallback: const ['serif'],
                                  fontWeight: FontWeight.w600,
                                  color: foreground,
                                ),
                              ),
                    ),
                  ),
                  Text(
                    'Projected value with XIRR applied',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: foreground.withValues(alpha: .72),
                    ),
                  ),
                  if (visible) ...[
                    Divider(
                      height: 24,
                      color: foreground.withValues(alpha: .2),
                    ),
                    _AmountLine(
                      'All Mutual Funds (${mfRate.toStringAsFixed(1)}%)',
                      mutualFundsEst,
                      foreground: foreground,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'STOCKS (INDIVIDUAL)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                        color: foreground.withValues(alpha: .6),
                      ),
                    ),
                    const SizedBox(height: 3),
                    for (final item in stockItems)
                      Padding(
                        padding: const EdgeInsets.only(left: 6, bottom: 2),
                        child: _AmountLine(
                          '${item.name} (${item.rate.toStringAsFixed(1)}%)',
                          '${currency(item.invested.round())} (Est: ${currency(item.projected.round())})',
                          foreground: foreground,
                        ),
                      ),
                    _AmountLine(
                      'Stocks Total',
                      stockTotalText,
                      bold: true,
                      foreground: foreground,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'GOVERNMENT SCHEMES (INDIVIDUAL)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                        color: foreground.withValues(alpha: .6),
                      ),
                    ),
                    const SizedBox(height: 3),
                    for (final item in govtItems)
                      Padding(
                        padding: const EdgeInsets.only(left: 6, bottom: 2),
                        child: _AmountLine(
                          '${item.name} (${item.rate.toStringAsFixed(1)}%)',
                          '${currency(item.invested.round())} (Est: ${currency(item.projected.round())})',
                          foreground: foreground,
                        ),
                      ),
                    _AmountLine(
                      'Govt. Schemes Total',
                      govtTotalText,
                      bold: true,
                      foreground: foreground,
                    ),
                  ],
                  if (range != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: foreground.withValues(alpha: .66),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            range!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color: foreground.withValues(alpha: .72),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
