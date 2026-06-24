import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/stations_provider.dart';

class StationListTile extends StatelessWidget {
  const StationListTile({
    super.key,
    required this.station,
    required this.selectedFuelType,
    required this.selectedBrand,
    required this.onTap,
    required this.onOpenDetail,
    this.onUpdatePrice,
  });

  final StationListItem station;
  final String? selectedFuelType;
  final String? selectedBrand;
  final VoidCallback onTap;
  final VoidCallback onOpenDetail;
  final VoidCallback? onUpdatePrice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isBrandSelected = selectedBrand != null &&
        station.brand != null &&
        station.brand!.toLowerCase() == selectedBrand!.toLowerCase();
    final selectedPrice =
        selectedFuelType != null ? station.priceForFuel(selectedFuelType!) : null;

    return Material(
      color: isBrandSelected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35) : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                            station.name,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (station.brand != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Chip(
                              label: Text(station.brand!, style: theme.textTheme.labelSmall),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${station.address} · ${(station.distanceM / 1000).toStringAsFixed(1)} km',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '★ ${station.avgRating.toStringAsFixed(1)} · ${l10n.reviewsCount(station.reviewCount)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (selectedFuelType != null) ...[
                    if (selectedPrice != null)
                      Text(
                        '${selectedPrice.price.toStringAsFixed(0)} AMD',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      )
                    else
                      Text(l10n.noPrice, style: theme.textTheme.bodySmall),
                    if (selectedPrice != null && selectedPrice.isStale)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.stalePrice,
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error),
                        ),
                      )
                    else if (selectedPrice?.reportedAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.hoursAgo(
                            DateTime.now().difference(selectedPrice!.reportedAt!).inHours.clamp(0, 999),
                          ),
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    if (onUpdatePrice != null &&
                        (selectedPrice == null || selectedPrice.needsUpdate))
                      IconButton(
                        tooltip: l10n.updatePrice,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: onUpdatePrice,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                  ],
                  IconButton(
                    tooltip: l10n.stations,
                    icon: const Icon(Icons.info_outline, size: 20),
                    onPressed: onOpenDetail,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
