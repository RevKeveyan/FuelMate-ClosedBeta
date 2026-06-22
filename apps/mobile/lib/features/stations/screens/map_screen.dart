import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import '../../../core/location/location_service.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/perf/perf_tracker.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/stations_provider.dart';
import '../widgets/banner_list.dart';
import '../widgets/station_list_tile.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  Point _center = const Point(
    latitude: LocationService.fallbackLatitude,
    longitude: LocationService.fallbackLongitude,
  );
  List<Map<String, dynamic>> _banners = [];
  YandexMapController? _mapController;

  @override
  void initState() {
    super.initState();
    PerfTracker.mark('map_open');
    WidgetsBinding.instance.addPostFrameCallback((_) => _initLocation());
  }

  Future<void> _initLocation() async {
    final location = await LocationService.getCurrentOrFallback();
    if (!mounted) return;
    setState(() {
      _center = Point(latitude: location.latitude, longitude: location.longitude);
    });
    await _mapController?.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _center, zoom: 12),
      ),
    );
    await _loadStations();
    await _loadBanners();
  }

  Future<void> _loadStations() async {
    final fuelType = ref.read(selectedFuelTypeProvider);
    await ref.read(stationsProvider.notifier).loadNearby(
          lat: _center.latitude,
          lng: _center.longitude,
          fuelType: fuelType,
        );
    PerfTracker.complete('map_open');
  }

  Future<void> _loadBanners() async {
    if (!ref.read(authProvider).isAuthenticated) return;
    try {
      final response = await ref.read(dioProvider).get('/banners/home', queryParameters: {
        'lat': _center.latitude,
        'lng': _center.longitude,
      });
      if (mounted) {
        setState(() {
          _banners = (response.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stationsState = ref.watch(stationsProvider);
    final selectedFuel = ref.watch(selectedFuelTypeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.map)),
      body: Column(
        children: [
          if (_banners.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: BannerList(banners: _banners),
            ),
          SizedBox(
            height: 280,
            child: YandexMap(
              onMapCreated: (controller) {
                _mapController = controller;
                controller.moveCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(target: _center, zoom: 12),
                  ),
                );
              },
              mapObjects: stationsState.stations
                  .map(
                    (s) => PlacemarkMapObject(
                      mapId: MapObjectId(s.id),
                      point: Point(latitude: s.latitude, longitude: s.longitude),
                      opacity: 1,
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: ['AI-95', 'AI-92', 'DIESEL'].map((code) {
                final selected = selectedFuel == code;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(code),
                    selected: selected,
                    onSelected: (_) {
                      ref.read(selectedFuelTypeProvider.notifier).state = code;
                      _loadStations();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _buildStationList(context, stationsState, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildStationList(BuildContext context, StationsState state, AppLocalizations l10n) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.error),
            const SizedBox(height: 8),
            FilledButton(onPressed: _loadStations, child: Text(l10n.retry)),
          ],
        ),
      );
    }
    if (state.stations.isEmpty) {
      return Center(child: Text(l10n.noStations));
    }
    return ListView.builder(
      itemCount: state.stations.length,
      itemBuilder: (context, index) {
        final station = state.stations[index];
        return StationListTile(
          station: station,
          onTap: () => context.push('/stations/${station.id}'),
        );
      },
    );
  }
}
