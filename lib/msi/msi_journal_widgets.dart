part of 'msi_report_screen.dart';

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.masthead = false});

  final String text;
  final bool masthead;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: TextStyle(
        fontFamily: 'Georgia',
        fontFamilyFallback: const ['Times New Roman', 'serif'],
        fontSize:
            masthead ? (MediaQuery.sizeOf(context).width < 600 ? 38 : 54) : 32,
        height: 1.15,
        letterSpacing: masthead ? -1.6 : -0.6,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class _Kicker extends StatelessWidget {
  const _Kicker(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.tertiary,
      letterSpacing: 1.6,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _Masthead extends StatelessWidget {
  const _Masthead({required this.user, required this.onUser});
  final String user;
  final ValueChanged<String> onUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.menu_book_outlined, size: 20, color: scheme.tertiary),
            const SizedBox(width: 10),
            const Flexible(child: _Kicker('Personal finance')),
            const SizedBox(width: 12),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Heading('Investment journal', masthead: true),
                const SizedBox(height: 4),
                Text(
                  'A considered view of your contributions.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            PopupMenuButton<String>(
              tooltip: 'Switch investor',
              initialValue: user,
              onSelected: onUser,
              itemBuilder:
                  (_) => [
                    for (final name in const ['Kalyan', 'Layan'])
                      CheckedPopupMenuItem(
                        value: name,
                        checked: name == user,
                        child: Text(name),
                      ),
                  ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_outline, color: scheme.primary, size: 19),
                    const SizedBox(width: 8),
                    Text(user, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more_rounded,
                      color: scheme.onSurfaceVariant,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(height: 3, thickness: 2, color: scheme.onSurface),
        const SizedBox(height: 3),
        Divider(height: 1, color: scheme.onSurface),
      ],
    );
  }
}

class _JournalMargin extends StatelessWidget {
  const _JournalMargin({
    required this.total,
    required this.market,
    required this.government,
    required this.visible,
    required this.onToggle,
    this.range,
  });
  final String total, market, government;
  final String? range;
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onPrimaryContainer;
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        total,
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
                    Divider(
                      height: 24,
                      color: foreground.withValues(alpha: .2),
                    ),
                    _AmountLine('Funds & stocks', market),
                    _AmountLine('Govt. schemes', government),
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
  const _AmountLine(this.label, this.amount, {this.bold = false});
  final String label, amount;
  final bool bold;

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
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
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
                const Expanded(child: _Kicker('Contribution mix')),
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
                child: LayoutBuilder(
                  builder: (_, bounds) {
                    var left = 0.0;
                    final segments = <Widget>[];
                    for (final item in active) {
                      final width = bounds.maxWidth * item.entry.value / total;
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
    this.currency,
  );

  final String label;
  final double amount;
  final double platformTotal;
  final Color color;
  final String Function(num, {bool symbol, bool compact}) currency;

  @override
  Widget build(BuildContext context) {
    final share = platformTotal > 0 ? amount / platformTotal : 0.0;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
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
            child: LinearProgressIndicator(
              value: share,
              minHeight: 4,
              color: color,
              backgroundColor: color.withValues(alpha: .14),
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
  }
}

class _PlatformLine extends StatelessWidget {
  const _PlatformLine({
    super.key,
    required this.platform,
    required this.total,
    required this.funds,
  });
  final _Platform platform;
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
            color: platform.color.withValues(alpha: .14),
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
      _Heading(title),
      const SizedBox(height: 8),
      Text(message),
      const SizedBox(height: 16),
      FilledButton.tonal(onPressed: onPressed, child: Text(action)),
    ],
  );
}
