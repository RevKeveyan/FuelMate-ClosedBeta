import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import '../utils/cs_price_format.dart';
import '../theme/carspace_colors.dart';
import '../../features/stations/providers/stations_provider.dart';

class CsMapMarkers {
  static List<PlacemarkMapObject> build({
    required List<StationListItem> stations,
    required String? selectedFuelCode,
    required CarSpaceColors colors,
    void Function(String stationId)? onTap,
  }) {
    return stations.map((station) {
      final price = selectedFuelCode != null ? station.priceForFuel(selectedFuelCode) : null;
      final priceLabel = price != null ? formatDramPrice(price.price) : null;
      return PlacemarkMapObject(
        mapId: MapObjectId(station.id),
        point: Point(latitude: station.latitude, longitude: station.longitude),
        opacity: 1,
        onTap: onTap != null ? (_, __) => onTap(station.id) : null,
        text: priceLabel != null
            ? PlacemarkText(
                text: priceLabel,
                style: PlacemarkTextStyle(
                  color: colors.primary,
                  outlineColor: colors.card,
                  size: 12,
                  placement: TextStylePlacement.top,
                ),
              )
            : null,
      );
    }).toList();
  }
}
