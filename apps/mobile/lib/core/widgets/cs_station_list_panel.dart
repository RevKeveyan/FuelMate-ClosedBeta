import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';
import 'cs_brand_chip_row.dart';
import 'cs_station_card.dart';

class CsStationListPanel extends StatelessWidget {
  const CsStationListPanel({
    super.key,
    required this.isLoading,
    required this.error,
    required this.stations,
    required this.stationsNearbyLabel,
    required this.nearestLabel,
    required this.allBrandsLabel,
    required this.noStationsLabel,
    required this.errorLabel,
    required this.retryLabel,
    required this.stalePriceLabel,
    required this.noPriceLabel,
    required this.selectedFuel,
    required this.selectedBrand,
    required this.colors,
    required this.onRetry,
    required this.onAllBrandsTap,
    required this.onClearBrand,
    required this.onRefresh,
    required this.onBrandTap,
    required this.onOpenDetail,
    this.onUpdatePrice,
    this.hoursAgoLabel,
  });

  final bool isLoading;
  final String? error;
  final List<CsStationListItem> stations;
  final String stationsNearbyLabel;
  final String nearestLabel;
  final String allBrandsLabel;
  final String noStationsLabel;
  final String errorLabel;
  final String retryLabel;
  final String stalePriceLabel;
  final String noPriceLabel;
  final String? selectedFuel;
  final String? selectedBrand;
  final CarSpaceColors colors;
  final VoidCallback onRetry;
  final VoidCallback onAllBrandsTap;
  final VoidCallback onClearBrand;
  final Future<void> Function() onRefresh;
  final void Function(String? brand) onBrandTap;
  final void Function(String stationId) onOpenDetail;
  final void Function(String stationId)? onUpdatePrice;
  final String Function(int hours)? hoursAgoLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isLoading && stations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorLabel),
            const SizedBox(height: 8),
            FilledButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      );
    }

    return ColoredBox(
      color: colors.sheet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                Expanded(child: Text(stationsNearbyLabel, style: theme.textTheme.titleMedium)),
                Icon(Symbols.swap_vert, size: 18, color: colors.sub),
                const SizedBox(width: 4),
                Text(nearestLabel, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: CsBrandChipRow(
              allLabel: allBrandsLabel,
              selectedBrand: selectedBrand,
              onAllTap: onAllBrandsTap,
              onClearBrand: onClearBrand,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: stations.isEmpty
                ? Center(child: Text(noStationsLabel))
                : RefreshIndicator(
                    onRefresh: onRefresh,
                    child: ListView.builder(
                      itemCount: stations.length,
                      itemBuilder: (context, index) {
                        final station = stations[index];
                        final isBrandSelected = selectedBrand != null &&
                            station.brand != null &&
                            station.brand!.toLowerCase() == selectedBrand!.toLowerCase();
                        return CsStationCard(
                          name: station.name,
                          address: station.address,
                          distanceKm: station.distanceKm,
                          rating: station.rating,
                          reviewCount: station.reviewCount,
                          reviewsCountLabel: station.reviewsCountLabel,
                          brand: station.brand,
                          priceText: station.priceText,
                          noPriceLabel: station.priceText == null && selectedFuel != null ? noPriceLabel : null,
                          isStale: station.isStale,
                          staleLabel: stalePriceLabel,
                          hoursAgoLabel: station.hoursAgoLabel,
                          highlighted: isBrandSelected,
                          onTap: () => onBrandTap(station.brand),
                          onLongPress: () => onOpenDetail(station.id),
                          onOpenDetail: () => onOpenDetail(station.id),
                          onUpdatePrice: station.canUpdatePrice && onUpdatePrice != null
                              ? () => onUpdatePrice!(station.id)
                              : null,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class CsStationListItem {
  const CsStationListItem({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.reviewsCountLabel,
    this.brand,
    this.priceText,
    this.isStale = false,
    this.hoursAgoLabel,
    this.canUpdatePrice = false,
  });

  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final String reviewsCountLabel;
  final String? brand;
  final String? priceText;
  final bool isStale;
  final String? hoursAgoLabel;
  final bool canUpdatePrice;
}
