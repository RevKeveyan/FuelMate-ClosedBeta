import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';
import 'cs_station_card.dart';
import 'cs_station_list_panel.dart';

class CsStationBottomSheet extends StatelessWidget {
  const CsStationBottomSheet({
    super.key,
    required this.isLoading,
    required this.error,
    required this.stations,
    required this.stationsNearbyLabel,
    required this.stationsCountLabel,
    required this.nearestLabel,
    required this.noStationsLabel,
    required this.errorLabel,
    required this.retryLabel,
    required this.stalePriceLabel,
    required this.noPriceLabel,
    required this.selectedFuel,
    required this.selectedBrand,
    required this.colors,
    required this.onRetry,
    required this.onRefresh,
    required this.onBrandTap,
    required this.onOpenDetail,
    this.onUpdatePrice,
    this.scrollController,
    this.showGrabber = true,
    this.highlightedStationId,
  });

  final bool isLoading;
  final String? error;
  final List<CsStationListItem> stations;
  final String stationsNearbyLabel;
  final String stationsCountLabel;
  final String nearestLabel;
  final String noStationsLabel;
  final String errorLabel;
  final String retryLabel;
  final String stalePriceLabel;
  final String noPriceLabel;
  final String? selectedFuel;
  final String? selectedBrand;
  final CarSpaceColors colors;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final void Function(String? brand) onBrandTap;
  final void Function(String stationId) onOpenDetail;
  final void Function(String stationId)? onUpdatePrice;
  final ScrollController? scrollController;
  final bool showGrabber;
  final String? highlightedStationId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.sheet,
        borderRadius: showGrabber
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : null,
        boxShadow: showGrabber
            ? [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showGrabber)
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.grab,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stationsNearbyLabel, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(stationsCountLabel, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.chip,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Symbols.swap_vert, size: 16, color: colors.sub),
                      const SizedBox(width: 4),
                      Text(
                        nearestLabel,
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, theme)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme) {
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
    if (stations.isEmpty) {
      return Center(child: Text(noStationsLabel));
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: scrollController,
        itemCount: stations.length,
        itemBuilder: (context, index) {
          final station = stations[index];
          final isBrandSelected = selectedBrand != null &&
              station.brand != null &&
              station.brand!.toLowerCase() == selectedBrand!.toLowerCase();
          final isCheapest = highlightedStationId != null && station.id == highlightedStationId;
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
            highlighted: isBrandSelected || isCheapest,
            onTap: () => onBrandTap(station.brand),
            onLongPress: () => onOpenDetail(station.id),
            onOpenDetail: () => onOpenDetail(station.id),
            onUpdatePrice: station.isStale && station.canUpdatePrice && onUpdatePrice != null
                ? () => onUpdatePrice!(station.id)
                : null,
          );
        },
      ),
    );
  }
}
