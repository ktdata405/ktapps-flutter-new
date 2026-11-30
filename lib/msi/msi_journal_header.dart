import 'package:flutter/material.dart';

class JournalHeading extends StatelessWidget {
  const JournalHeading(this.text, {super.key, this.masthead = false});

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

class JournalKicker extends StatelessWidget {
  const JournalKicker(this.label, {super.key});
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

class JournalMasthead extends StatelessWidget {
  const JournalMasthead({
    super.key,
    required this.title,
    required this.description,
    required this.user,
    required this.onUser,
  });
  final String title, description, user;
  final ValueChanged<String> onUser;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.menu_book_outlined, size: 20, color: scheme.tertiary),
            const SizedBox(width: 10),
            const Flexible(child: JournalKicker('Personal finance')),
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
                JournalHeading(title, masthead: true),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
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
                    Text(user, style: theme.textTheme.labelLarge),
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
