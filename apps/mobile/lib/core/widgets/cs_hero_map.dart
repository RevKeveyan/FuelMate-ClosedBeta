import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import '../config/mapkit_config.dart';
import '../theme/carspace_colors.dart';
import '../theme/carspace_typography.dart';

class CsHeroMap extends StatefulWidget {
  const CsHeroMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.priceLabel,
  });

  final double latitude;
  final double longitude;
  final String? priceLabel;

  @override
  State<CsHeroMap> createState() => _CsHeroMapState();
}

class _CsHeroMapState extends State<CsHeroMap> {
  bool _mapkitAvailable = false;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    MapKitConfig.hasValidMapKitKey().then((available) async {
      final blocked = await MapKitConfig.isRenderBlocked();
      if (mounted) {
        setState(() {
          _mapkitAvailable = available && !blocked;
          _checked = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final point = Point(latitude: widget.latitude, longitude: widget.longitude);

    return SizedBox(
      height: 180,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_checked)
            ColoredBox(color: colors.mapBg, child: const Center(child: CircularProgressIndicator()))
          else if (_mapkitAvailable)
            YandexMap(
              onMapCreated: (controller) {
                controller.moveCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(target: point, zoom: 15),
                  ),
                );
              },
              mapObjects: [
                PlacemarkMapObject(
                  mapId: const MapObjectId('hero_pin'),
                  point: point,
                  opacity: 1,
                ),
              ],
            )
          else
            ColoredBox(
              color: colors.mapBg,
              child: Icon(Icons.location_on, size: 64, color: colors.primary.withValues(alpha: 0.3)),
            ),
          if (widget.priceLabel != null)
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.priceLabel!,
                  style: CarSpaceTypography.priceStyle(colors, size: 18).copyWith(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
