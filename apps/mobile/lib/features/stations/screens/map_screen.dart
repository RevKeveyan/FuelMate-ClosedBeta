import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import '../../../core/config/mapkit_config.dart';
import '../../../core/location/location_service.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/perf/perf_tracker.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/utils/cs_price_format.dart';
import '../../../core/widgets/cs_app_header.dart';
import '../../../core/widgets/cs_banner_card.dart';
import '../../../core/widgets/cs_fuel_chip_row.dart';
import '../../../core/widgets/cs_map_marker.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/widgets/cs_station_bottom_sheet.dart';
import '../../../core/widgets/cs_station_list_panel.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../fuel_types/providers/fuel_types_provider.dart';
import '../providers/stations_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static const double _sheetDefaultSize = 0.48;
  static const double _sheetMinSize = 0.15;
  static const double _sheetMaxSize = 0.88;
  static const Duration _mapHealthTimeout = Duration(seconds: 4);
  static const Duration _mapMountDelay = Duration(milliseconds: 800);

  Point _center = const Point(
    latitude: LocationService.fallbackLatitude,
    longitude: LocationService.fallbackLongitude,
  );
  List<Map<String, dynamic>> _banners = [];
  YandexMapController? _mapController;
  bool _mapkitAvailable = false;
  bool _mapkitChecked = false;
  bool _mountYandexMap = false;
  bool _mapHealthy = false;
  int _finishedCameraUpdates = 0;
  DateTime? _mapMountedAt;
  Timer? _mapHealthWatchdog;
  Timer? _mapMountTimer;
  final DraggableScrollableController _sheetController = DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    PerfTracker.mark('map_open');
    _checkMapKit();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initLocation());
  }

  @override
  void dispose() {
    _cancelMapHealthWatchdog();
    _mapMountTimer?.cancel();
    _sheetController.dispose();
    super.dispose();
  }

  double get _sheetInitialSize =>
      _mapkitAvailable && _mountYandexMap && _mapHealthy ? _sheetDefaultSize : _sheetMaxSize;

  bool get _showMapRecoveryBanner =>
      _mapkitAvailable && (!_mountYandexMap || !_mapHealthy);

  Future<void> _checkMapKit() async {
    final canShow = await MapKitConfig.canShowMap();
    if (!mounted) return;
    setState(() {
      _mapkitAvailable = canShow;
      _mapkitChecked = true;
      _mountYandexMap = false;
    });
    if (canShow) {
      _expandSheet();
      _scheduleMapMount();
    } else {
      _expandSheet();
    }
  }

  void _scheduleMapMount() {
    _mapMountTimer?.cancel();
    _mapMountTimer = Timer(_mapMountDelay, () {
      if (!mounted || !_mapkitAvailable) return;
      setState(() => _mountYandexMap = true);
    });
  }

  void _cancelMapMount() {
    _mapMountTimer?.cancel();
    _mapMountTimer = null;
    _mountYandexMap = false;
  }

  void _cancelMapHealthWatchdog() {
    _mapHealthWatchdog?.cancel();
    _mapHealthWatchdog = null;
  }

  void _scheduleMapHealthWatchdog() {
    _cancelMapHealthWatchdog();
    _mapHealthWatchdog = Timer(_mapHealthTimeout, () {
      if (!mounted || _mapHealthy || !_mapkitAvailable) return;
      _handleMapFailure();
    });
  }

  void _markMapHealthy() {
    if (_mapHealthy) return;
    _cancelMapHealthWatchdog();
    setState(() => _mapHealthy = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sheetController.isAttached) return;
      _sheetController.animateTo(
        _sheetDefaultSize,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _onCameraPositionChanged(
    CameraPosition position,
    CameraUpdateReason reason,
    bool finished,
  ) {
    if (!finished) return;
    if (reason == CameraUpdateReason.gestures) {
      _markMapHealthy();
      return;
    }
    _finishedCameraUpdates++;
    final mountedAt = _mapMountedAt;
    if (mountedAt != null &&
        _finishedCameraUpdates >= 2 &&
        DateTime.now().difference(mountedAt) >= const Duration(seconds: 2)) {
      _markMapHealthy();
    }
  }

  void _onMapTap(Point point) => _markMapHealthy();

  Future<void> _handleMapFailure() async {
    _cancelMapHealthWatchdog();
    _cancelMapMount();
    _mapController = null;
    _mapMountedAt = null;
    await MapKitConfig.setRenderBlocked(true);
    if (!mounted) return;
    setState(() {
      _mapkitAvailable = false;
      _mapHealthy = false;
      _mountYandexMap = false;
    });
    _expandSheet();
  }

  Future<void> _switchToListOnly() => _handleMapFailure();

  void _expandSheet() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sheetController.isAttached) return;
      _sheetController.animateTo(
        _sheetMaxSize,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      ref.read(stationListPanelOpenProvider.notifier).state = true;
    });
  }

  void _onMapCreated(YandexMapController controller) {
    _mapController = controller;
    _mapMountedAt = DateTime.now();
    _finishedCameraUpdates = 0;
    _scheduleMapHealthWatchdog();
    controller.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _center, zoom: 12),
      ),
    );
  }

  Future<void> _initLocation() async {
    final location = await LocationService.getCurrentOrFallback();
    if (!mounted) return;
    setState(() {
      _center = Point(latitude: location.latitude, longitude: location.longitude);
    });
    if (_mapkitAvailable) {
      await _mapController?.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _center, zoom: 12),
        ),
      );
    }
    await _loadStations();
    await _loadBanners();
  }

  Future<void> _loadStations() async {
    final fuelType = ref.read(selectedFuelTypeProvider);
    final brand = ref.read(selectedBrandProvider);
    await ref.read(stationsProvider.notifier).loadNearby(
          lat: _center.latitude,
          lng: _center.longitude,
          fuelType: fuelType,
          brand: brand,
        );
    PerfTracker.complete('map_open');
  }

  void _toggleBrandFilter(String? brand) {
    final current = ref.read(selectedBrandProvider);
    ref.read(selectedBrandProvider.notifier).state =
        current != null && brand != null && current.toLowerCase() == brand.toLowerCase() ? null : brand;
    _loadStations();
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

  Future<void> _recenter() async {
    final location = await LocationService.getCurrentOrFallback();
    if (!mounted) return;
    final point = Point(latitude: location.latitude, longitude: location.longitude);
    setState(() => _center = point);
    await _mapController?.moveCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: point, zoom: 13)),
    );
    await _loadStations();
  }

  void _toggleSheet() {
    final open = ref.read(stationListPanelOpenProvider);
    final target = open ? _sheetMinSize : _sheetDefaultSize;
    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    ref.read(stationListPanelOpenProvider.notifier).state = !open;
  }

  void _openSearch(List<StationListItem> stations) {
    final l10n = AppLocalizations.of(context)!;
    showSearch<String?>(
      context: context,
      delegate: _StationSearchDelegate(stations: stations, l10n: l10n),
    ).then((stationId) {
      if (stationId != null && mounted) {
        context.push('/stations/$stationId');
      }
    });
  }

  String? _cheapestStationId(List<StationListItem> stations, String? selectedFuel) {
    if (selectedFuel == null) return null;
    String? bestId;
    double? bestPrice;
    for (final station in stations) {
      final price = station.priceForFuel(selectedFuel);
      if (price == null) continue;
      if (bestPrice == null || price.price < bestPrice) {
        bestPrice = price.price;
        bestId = station.id;
      }
    }
    return bestId;
  }

  List<CsStationListItem> _toListItems(
    List<StationListItem> stations,
    String? selectedFuel,
    AppLocalizations l10n,
    bool isAuthenticated,
  ) {
    return stations.map((station) {
      final selectedPrice = selectedFuel != null ? station.priceForFuel(selectedFuel) : null;
      return CsStationListItem(
        id: station.id,
        name: station.name,
        address: station.address,
        distanceKm: station.distanceM / 1000,
        rating: station.avgRating,
        reviewCount: station.reviewCount,
        reviewsCountLabel: l10n.reviewsCount(station.reviewCount),
        brand: station.brand,
        priceText: selectedFuel != null && selectedPrice != null
            ? formatDramPrice(selectedPrice.price)
            : null,
        isStale: selectedPrice?.isStale ?? false,
        hoursAgoLabel: selectedPrice?.reportedAt != null
            ? l10n.hoursAgo(
                DateTime.now().difference(selectedPrice!.reportedAt!).inHours.clamp(0, 999),
              )
            : null,
        canUpdatePrice: isAuthenticated &&
            selectedFuel != null &&
            (selectedPrice == null || selectedPrice.needsUpdate),
      );
    }).toList();
  }

  Widget _buildMapLayer(StationsState stationsState, CarSpaceColors colors) {
    if (!_mapkitChecked) {
      return ColoredBox(
        color: colors.mapBg,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!_mapkitAvailable) {
      return ColoredBox(
        color: colors.mapBg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              AppLocalizations.of(context)!.mapkitKeyRequired,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }
    if (!_mountYandexMap) {
      return ColoredBox(
        color: colors.mapBg,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return YandexMap(
      onMapCreated: _onMapCreated,
      onCameraPositionChanged: _onCameraPositionChanged,
      onMapTap: _onMapTap,
      mapObjects: CsMapMarkers.build(
        stations: stationsState.stations,
        selectedFuelCode: ref.read(selectedFuelTypeProvider),
        colors: colors,
        onTap: (id) => context.push('/stations/$id'),
      ),
    );
  }

  Widget _buildMapRecoveryBanner(AppLocalizations l10n, CarSpaceColors colors) {
    if (!_showMapRecoveryBanner) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        elevation: 4,
        shadowColor: colors.shadow,
        borderRadius: BorderRadius.circular(12),
        color: colors.card,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.mapNotLoading,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              TextButton(
                onPressed: _switchToListOnly,
                child: Text(l10n.useListView),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFuelChips(String allLabel, List<String> fuelCodes, String? selectedFuel) {
    return CsFuelChipRow(
      allLabel: allLabel,
      fuelCodes: fuelCodes,
      selectedCode: selectedFuel,
      onCard: true,
      onSelected: (code) {
        ref.read(selectedFuelTypeProvider.notifier).state = code;
        _loadStations();
      },
    );
  }

  Widget _buildLocateFab(CarSpaceColors colors) {
    return Material(
      elevation: 2,
      shadowColor: colors.shadow.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(28),
      color: colors.card,
      child: InkWell(
        onTap: _recenter,
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(Symbols.my_location, color: colors.primary, size: 24),
        ),
      ),
    );
  }

  Widget _buildSheetContent({
    required StationsState stationsState,
    required AppLocalizations l10n,
    required CarSpaceColors colors,
    required List<CsStationListItem> listItems,
    required String? selectedFuel,
    required String? selectedBrand,
    required String? highlightedStationId,
    ScrollController? scrollController,
    required bool showGrabber,
  }) {
    final fuelLabel = selectedFuel ?? l10n.allFuels;
    return CsStationBottomSheet(
      scrollController: scrollController,
      showGrabber: showGrabber,
      isLoading: stationsState.isLoading,
      error: stationsState.error,
      stations: listItems,
      stationsNearbyLabel: l10n.stationsNearby,
      stationsCountLabel: l10n.stationsNearbyCount(stationsState.stations.length, fuelLabel),
      nearestLabel: l10n.nearest,
      noStationsLabel: l10n.noStations,
      errorLabel: l10n.error,
      retryLabel: l10n.retry,
      stalePriceLabel: l10n.stalePrice,
      noPriceLabel: l10n.noPrice,
      selectedFuel: selectedFuel,
      selectedBrand: selectedBrand,
      colors: colors,
      highlightedStationId: highlightedStationId,
      onRetry: _loadStations,
      onRefresh: _loadStations,
      onBrandTap: _toggleBrandFilter,
      onOpenDetail: (id) => context.push('/stations/$id'),
      onUpdatePrice: (id) async {
        final updated = await context.push<bool>('/stations/$id/update-price');
        if (updated == true && mounted) await _loadStations();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stationsState = ref.watch(stationsProvider);
    final selectedFuel = ref.watch(selectedFuelTypeProvider);
    final selectedBrand = ref.watch(selectedBrandProvider);
    final listPanelOpen = ref.watch(stationListPanelOpenProvider);
    final fuelTypes = ref.watch(fuelTypesProvider);
    final colors = CarSpaceColors.of(context);
    final isAuthenticated = ref.watch(authProvider).isAuthenticated;

    final fuelCodes = fuelTypes.maybeWhen(
      data: (types) => types.map((t) => t.code).toList(),
      orElse: () => <String>[],
    );

    final listItems = _toListItems(stationsState.stations, selectedFuel, l10n, isAuthenticated);
    final highlightedStationId = _cheapestStationId(stationsState.stations, selectedFuel);

    return CsScreenScaffold(
      body: Column(
        children: [
          CsAppHeader(
            location: l10n.locationDefault,
            panelOpen: listPanelOpen,
            onSearchTap: () => _openSearch(stationsState.stations),
            onTogglePanel: _toggleSheet,
          ),
          if (_banners.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: CsBannerList(
                banners: _banners,
                onDismiss: (index) => setState(() => _banners.removeAt(index)),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final useSplitLayout = constraints.maxWidth >= 700;

                if (useSplitLayout) {
                  return Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Stack(
                          children: [
                            Positioned.fill(child: _buildMapLayer(stationsState, colors)),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: _buildMapRecoveryBanner(l10n, colors),
                            ),
                            Positioned(
                              top: _showMapRecoveryBanner ? 56 : 0,
                              left: 0,
                              right: 0,
                              child: _buildFuelChips(l10n.allFuels, fuelCodes, selectedFuel),
                            ),
                            Positioned(
                              right: 16,
                              bottom: 16,
                              child: _buildLocateFab(colors),
                            ),
                          ],
                        ),
                      ),
                      if (listPanelOpen)
                        Expanded(
                          flex: 2,
                          child: _buildSheetContent(
                            stationsState: stationsState,
                            l10n: l10n,
                            colors: colors,
                            listItems: listItems,
                            selectedFuel: selectedFuel,
                            selectedBrand: selectedBrand,
                            highlightedStationId: highlightedStationId,
                            showGrabber: false,
                          ),
                        ),
                    ],
                  );
                }

                return Stack(
                  children: [
                    Positioned.fill(child: _buildMapLayer(stationsState, colors)),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: _buildMapRecoveryBanner(l10n, colors),
                    ),
                    Positioned(
                      top: _showMapRecoveryBanner ? 56 : 0,
                      left: 0,
                      right: 0,
                      child: _buildFuelChips(l10n.allFuels, fuelCodes, selectedFuel),
                    ),
                    ListenableBuilder(
                      listenable: _sheetController,
                      builder: (context, _) {
                        final sheetSize = _sheetController.isAttached
                            ? _sheetController.size
                            : _sheetDefaultSize;
                        return Positioned(
                          right: 16,
                          bottom: constraints.maxHeight * sheetSize + 16,
                          child: _buildLocateFab(colors),
                        );
                      },
                    ),
                    DraggableScrollableSheet(
                      controller: _sheetController,
                      initialChildSize: _sheetInitialSize,
                      minChildSize: _sheetMinSize,
                      maxChildSize: _sheetMaxSize,
                      snap: true,
                      snapSizes: const [_sheetMinSize, _sheetDefaultSize, _sheetMaxSize],
                      builder: (context, scrollController) {
                        return _buildSheetContent(
                          stationsState: stationsState,
                          l10n: l10n,
                          colors: colors,
                          listItems: listItems,
                          selectedFuel: selectedFuel,
                          selectedBrand: selectedBrand,
                          highlightedStationId: highlightedStationId,
                          scrollController: scrollController,
                          showGrabber: true,
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StationSearchDelegate extends SearchDelegate<String?> {
  _StationSearchDelegate({required this.stations, required this.l10n}) : super(searchFieldLabel: l10n.searchService);

  final List<StationListItem> stations;
  final AppLocalizations l10n;

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(
        onPressed: () => query = '',
        icon: const Icon(Icons.clear),
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final q = query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? stations
        : stations.where((s) {
            return s.name.toLowerCase().contains(q) ||
                s.address.toLowerCase().contains(q) ||
                (s.brand?.toLowerCase().contains(q) ?? false);
          }).toList();

    if (filtered.isEmpty) {
      return Center(child: Text(l10n.noStations));
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (_, index) {
        final station = filtered[index];
        return ListTile(
          title: Text(station.name),
          subtitle: Text(station.address),
          onTap: () => close(context, station.id),
        );
      },
    );
  }
}
