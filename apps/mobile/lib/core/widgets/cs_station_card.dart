import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';
import '../utils/cs_brand_color.dart';
import '../theme/carspace_typography.dart';

class CsPriceText extends StatelessWidget {
  const CsPriceText({
    super.key,
    required this.price,
    this.unit = 'AMD/L',
    this.size = 28,
  });

  final String price;
  final String unit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(price, style: CarSpaceTypography.priceStyle(colors, size: size)),
        Text(unit, style: CarSpaceTypography.priceLabel(colors)),
      ],
    );
  }
}

class CsStationCard extends StatelessWidget {
  const CsStationCard({
    super.key,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    this.reviewsCountLabel,
    this.brand,
    this.priceText,
    this.noPriceLabel,
    this.isStale = false,
    this.staleLabel,
    this.hoursAgoLabel,
    this.highlighted = false,
    this.onTap,
    this.onLongPress,
    this.onOpenDetail,
    this.onUpdatePrice,
    this.onRemove,
    this.trailingFavorite = false,
    this.isFavorite = false,
  });

  final String name;
  final String address;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final String? reviewsCountLabel;
  final String? brand;
  final String? priceText;
  final String? noPriceLabel;
  final bool isStale;
  final String? staleLabel;
  final String? hoursAgoLabel;
  final bool highlighted;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onOpenDetail;
  final VoidCallback? onUpdatePrice;
  final VoidCallback? onRemove;
  final bool trailingFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    final reviewsLabel = reviewsCountLabel ?? '$reviewCount reviews';
    return Material(
      color: highlighted ? colors.primaryContainer.withValues(alpha: 0.35) : colors.card,
      child: InkWell(
        onTap: onTap ?? onOpenDetail,
        onLongPress: onLongPress ?? onOpenDetail,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (brand != null) _buildBrandTag(brand!, theme),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$address · ${distanceKm.toStringAsFixed(1)} km',
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Symbols.star, size: 14, color: colors.amber, fill: 1),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${rating.toStringAsFixed(1)} · $reviewsLabel',
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 88),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (priceText != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          priceText!,
                          style: CarSpaceTypography.priceStyle(colors, size: 16).copyWith(
                            color: isStale ? colors.stale : null,
                          ),
                        ),
                      )
                    else if (noPriceLabel != null)
                      Text(
                        noPriceLabel!,
                        style: theme.textTheme.labelSmall?.copyWith(color: colors.sub),
                        textAlign: TextAlign.end,
                      ),
                    if (isStale && staleLabel != null)
                      Text(
                        staleLabel!,
                        style: theme.textTheme.labelSmall?.copyWith(color: colors.stale),
                        textAlign: TextAlign.end,
                      )
                    else if (hoursAgoLabel != null)
                      Text(
                        hoursAgoLabel!,
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (onUpdatePrice != null && isStale)
                      IconButton(
                        onPressed: onUpdatePrice,
                        icon: Icon(Symbols.edit, size: 18, color: colors.primary),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      )
                    else if (onOpenDetail != null)
                      Icon(
                        Symbols.chevron_right,
                        size: 22,
                        color: colors.sub,
                      ),
                    if (onRemove != null)
                      IconButton(
                        onPressed: onRemove,
                        icon: Icon(
                          trailingFavorite && isFavorite ? Symbols.favorite : Symbols.favorite_border,
                          size: 20,
                          color: colors.fav,
                          fill: isFavorite ? 1 : 0,
                        ),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandTag(String brand, ThemeData theme) {
    final tagStyle = brandTagStyle(brand);
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tagStyle.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        brand,
        style: theme.textTheme.labelSmall?.copyWith(
          color: tagStyle.foreground,
          fontWeight: FontWeight.w700,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
