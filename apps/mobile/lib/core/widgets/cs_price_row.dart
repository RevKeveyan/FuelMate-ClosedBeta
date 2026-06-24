import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';
import '../theme/carspace_typography.dart';

class CsPriceRow extends StatelessWidget {
  const CsPriceRow({
    super.key,
    required this.fuelCode,
    required this.priceText,
    required this.isStale,
    required this.staleLabel,
    required this.freshLabel,
    this.trustScore,
    this.onConfirm,
    this.confirmLabel,
  });

  final String fuelCode;
  final String priceText;
  final bool isStale;
  final String staleLabel;
  final String freshLabel;
  final int? trustScore;
  final VoidCallback? onConfirm;
  final String? confirmLabel;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(fuelCode, style: theme.textTheme.titleSmall),
                    if (trustScore != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.ring,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Symbols.verified, size: 12, color: colors.primary),
                            const SizedBox(width: 2),
                            Text('$trustScore%', style: theme.textTheme.labelSmall),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isStale ? colors.errorBg : colors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isStale ? staleLabel : freshLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isStale ? colors.stale : colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(priceText, style: CarSpaceTypography.priceStyle(colors, size: 18)),
              if (onConfirm != null && confirmLabel != null)
                TextButton.icon(
                  onPressed: onConfirm,
                  icon: Icon(Symbols.published_with_changes, size: 16, color: colors.primary),
                  label: Text(confirmLabel!),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
