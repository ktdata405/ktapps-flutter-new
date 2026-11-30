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
            const _Heading('Investment journal', masthead: true),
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
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_outline, color: scheme.primary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        user,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down),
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
    return Material(
      color: scheme.surfaceContainer,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.primary, width: 3)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 8, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: _Kicker('All-time summary')),
                IconButton(
                  onPressed: onToggle,
                  tooltip:
                      visible ? 'Hide summary totals' : 'Show summary totals',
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
              child: Text(
                total,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: const ['serif'],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Text('Total contributed'),
            if (visible) ...[
              const Divider(height: 24),
              _AmountLine('Funds & stocks', market),
              _AmountLine('Govt. schemes', government),
            ],
            if (range != null) ...[
              const SizedBox(height: 8),
              Text(
                range!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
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
            Text(
              'Contribution mix',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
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
              spacing: 16,
              runSpacing: 10,
              children: [
                for (final item in active)
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 140,
                      maxWidth: 250,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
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
                          NumberFormat('0.#%').format(item.entry.value / total),
                          style: Theme.of(context).textTheme.labelMedium,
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
