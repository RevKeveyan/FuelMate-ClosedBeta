import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_empty_state.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/widgets/cs_station_card.dart';
import '../../../l10n/app_localizations.dart';
import '../../fuel_types/providers/fuel_types_provider.dart';
import '../../stations/providers/stations_provider.dart';

enum _FavoritesSort { distance, recent }

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  _FavoritesSort _sort = _FavoritesSort.distance;
  Map<String, dynamic>? _lastRemoved;
  int? _lastRemovedIndex;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await ref.read(dioProvider).get('/favorites/stations');
      setState(() {
        _items = (response.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _sortedItems() {
    final items = List<Map<String, dynamic>>.from(_items);
    if (_sort == _FavoritesSort.distance) {
      items.sort((a, b) {
        final stationA = a['station'] as Map<String, dynamic>? ?? a;
        final stationB = b['station'] as Map<String, dynamic>? ?? b;
        final distA = (stationA['distanceM'] as num?)?.toInt() ?? 0;
        final distB = (stationB['distanceM'] as num?)?.toInt() ?? 0;
        return distA.compareTo(distB);
      });
    } else {
      items.sort((a, b) {
        final atA = a['createdAt']?.toString() ?? '';
        final atB = b['createdAt']?.toString() ?? '';
        return atB.compareTo(atA);
      });
    }
    return items;
  }

  Future<void> _remove(String stationId, int index) async {
    final item = _items[index];
    setState(() {
      _lastRemoved = item;
      _lastRemovedIndex = index;
      _items.removeAt(index);
    });
    await ref.read(dioProvider).delete('/favorites/stations/$stationId');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.removedFromFavorites),
        action: SnackBarAction(
          label: AppLocalizations.of(context)!.undo,
          onPressed: () async {
            if (_lastRemoved == null) return;
            await ref.read(dioProvider).post('/favorites/stations/$stationId');
            if (mounted) {
              setState(() {
                final idx = _lastRemovedIndex ?? _items.length;
                _items.insert(idx.clamp(0, _items.length), _lastRemoved!);
                _lastRemoved = null;
                _lastRemovedIndex = null;
              });
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = CarSpaceColors.of(context);
    final selectedFuel = ref.watch(selectedFuelTypeProvider);
    final sorted = _sortedItems();

    return CsScreenScaffold(
      body: Column(
        children: [
          CsBackHeader(
            title: l10n.favorites,
            subtitle: _items.isEmpty ? null : '${_items.length}',
          ),
          if (!_loading && _items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _SortChip(
                    icon: Symbols.near_me,
                    label: l10n.sortDistance,
                    selected: _sort == _FavoritesSort.distance,
                    colors: colors,
                    onTap: () => setState(() => _sort = _FavoritesSort.distance),
                  ),
                  const SizedBox(width: 8),
                  _SortChip(
                    icon: Symbols.history,
                    label: l10n.sortRecent,
                    selected: _sort == _FavoritesSort.recent,
                    colors: colors,
                    onTap: () => setState(() => _sort = _FavoritesSort.recent),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : sorted.isEmpty
                    ? CsEmptyState(
                        icon: Symbols.favorite_border,
                        title: l10n.noFavorites,
                        actionLabel: l10n.exploreMap,
                        onAction: () => context.go('/home'),
                      )
                    : ListView.builder(
                        itemCount: sorted.length,
                        itemBuilder: (_, i) {
                          final fav = sorted[i];
                          final station = fav['station'] as Map<String, dynamic>? ?? fav;
                          final id = station['id']?.toString() ?? fav['stationId']?.toString() ?? '';
                          final prices = station['currentPrices'] as List<dynamic>?;
                          Map<String, dynamic>? matchedPrice;
                          if (prices != null) {
                            for (final p in prices) {
                              final price = p as Map<String, dynamic>;
                              final code = price['fuelType']?['code']?.toString() ??
                                  price['fuelCode']?.toString();
                              if (selectedFuel == null || code == selectedFuel) {
                                matchedPrice = price;
                                break;
                              }
                            }
                          }
                          final priceValue = matchedPrice?['price'];
                          return CsStationCard(
                            name: station['name']?.toString() ?? '',
                            address: station['address']?.toString() ?? '',
                            distanceKm: (station['distanceM'] as num?)?.toDouble() != null
                                ? (station['distanceM'] as num).toDouble() / 1000
                                : 0,
                            rating: (station['avgRating'] as num?)?.toDouble() ?? 0,
                            reviewCount: (station['reviewCount'] as num?)?.toInt() ?? 0,
                            reviewsCountLabel: l10n.reviewsCount(
                              (station['reviewCount'] as num?)?.toInt() ?? 0,
                            ),
                            brand: station['brand']?.toString(),
                            priceText: priceValue != null ? '$priceValue AMD' : null,
                            noPriceLabel: priceValue == null && selectedFuel != null ? l10n.noPrice : null,
                            isFavorite: true,
                            trailingFavorite: true,
                            onOpenDetail: () => context.push('/stations/$id'),
                            onRemove: () {
                              final idx = _items.indexWhere((e) {
                                final s = e['station'] as Map<String, dynamic>? ?? e;
                                final sid = s['id']?.toString() ?? e['stationId']?.toString();
                                return sid == id;
                              });
                              if (idx >= 0) _remove(id, idx);
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final CarSpaceColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(icon, size: 16, color: selected ? colors.onPrimaryContainer : colors.sub),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: colors.chip,
      selectedColor: colors.primaryContainer,
      side: BorderSide(color: selected ? colors.primary : colors.line),
      labelStyle: TextStyle(
        color: selected ? colors.onPrimaryContainer : colors.ink,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }
}
