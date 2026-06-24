import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

class CsMenuItem {
  const CsMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class CsMenuSection {
  const CsMenuSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<CsMenuItem> items;
}

class CsGroupedMenu extends StatelessWidget {
  const CsGroupedMenu({super.key, required this.sections});

  final List<CsMenuSection> sections;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              section.title.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.line),
            ),
            child: Column(
              children: [
                for (var i = 0; i < section.items.length; i++) ...[
                  _MenuRow(item: section.items[i], colors: colors, theme: theme),
                  if (i < section.items.length - 1)
                    Divider(height: 1, color: colors.line, indent: 52),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.colors,
    required this.theme,
  });

  final CsMenuItem item;
  final CarSpaceColors colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, size: 20, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(item.label, style: theme.textTheme.titleSmall)),
            Icon(Symbols.chevron_right, size: 20, color: colors.sub),
          ],
        ),
      ),
    );
  }
}
