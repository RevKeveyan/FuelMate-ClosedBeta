import 'package:flutter/material.dart';
import '../providers/stations_provider.dart';

class StationListTile extends StatelessWidget {
  const StationListTile({super.key, required this.station, required this.onTap});

  final StationListItem station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final priceText = station.prices.isNotEmpty
        ? '${station.prices.first.fuelCode}: ${station.prices.first.price.toStringAsFixed(0)} AMD'
        : '';

    return ListTile(
      title: Text(station.name),
      subtitle: Text('${station.address}\n${(station.distanceM / 1000).toStringAsFixed(1)} km · ★ ${station.avgRating.toStringAsFixed(1)}'),
      trailing: priceText.isNotEmpty ? Text(priceText, style: const TextStyle(fontWeight: FontWeight.bold)) : null,
      isThreeLine: true,
      onTap: onTap,
    );
  }
}
