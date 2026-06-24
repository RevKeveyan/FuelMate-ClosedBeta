import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

class CsBannerCard extends StatelessWidget {
  const CsBannerCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.onDismiss,
    this.icon = Symbols.campaign,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onDismiss;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.onPrimaryContainer, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(color: colors.onPrimaryContainer),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.onPrimaryContainer),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: Icon(Symbols.close, size: 18, color: colors.onPrimaryContainer),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class CsBannerList extends StatelessWidget {
  const CsBannerList({
    super.key,
    required this.banners,
    required this.onDismiss,
    this.dismissLabel,
  });

  final List<Map<String, dynamic>> banners;
  final ValueChanged<int> onDismiss;
  final String? dismissLabel;

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (var i = 0; i < banners.length; i++)
          Dismissible(
            key: ValueKey('banner-$i-${banners[i]['id'] ?? i}'),
            direction: DismissDirection.horizontal,
            onDismissed: (_) => onDismiss(i),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: CarSpaceColors.of(context).errorBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Symbols.close, color: CarSpaceColors.of(context).error),
            ),
            child: CsBannerCard(
              title: banners[i]['title']?.toString() ?? '',
              subtitle: banners[i]['body']?.toString(),
              onDismiss: () => onDismiss(i),
            ),
          ),
      ],
    );
  }
}
