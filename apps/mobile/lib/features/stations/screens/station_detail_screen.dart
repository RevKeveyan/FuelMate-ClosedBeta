import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/perf/perf_tracker.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_hero_map.dart';
import '../../../core/widgets/cs_price_row.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/widgets/cs_sticky_action_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';

class StationDetailScreen extends ConsumerStatefulWidget {
  const StationDetailScreen({super.key, required this.stationId});

  final String stationId;

  @override
  ConsumerState<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends ConsumerState<StationDetailScreen> {
  Map<String, dynamic>? _station;
  bool _loading = true;
  bool _isFavorite = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    PerfTracker.mark('station_card_open');
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await ref.read(dioProvider).get('/stations/${widget.stationId}');
      if (ref.read(authProvider).isAuthenticated) {
        try {
          final favs = await ref.read(dioProvider).get('/favorites/stations');
          final ids = (favs.data as List<dynamic>)
              .map((f) => (f as Map<String, dynamic>)['stationId']?.toString() ?? (f['station'] as Map?)?['id']?.toString())
              .whereType<String>()
              .toSet();
          _isFavorite = ids.contains(widget.stationId);
        } catch (_) {}
      }
      setState(() {
        _station = response.data as Map<String, dynamic>;
        _loading = false;
      });
      PerfTracker.complete('station_card_open');
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await ref.read(dioProvider).delete('/favorites/stations/${widget.stationId}');
    } else {
      await ref.read(dioProvider).post('/favorites/stations/${widget.stationId}');
    }
    setState(() => _isFavorite = !_isFavorite);
  }

  Future<void> _confirmPrice(String priceId) async {
    await ref.read(dioProvider).post('/prices/$priceId/confirm');
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.priceConfirmedMsg)),
      );
    }
  }

  Future<void> _shareStation() async {
    final name = _station?['name']?.toString() ?? 'Station';
    await Clipboard.setData(ClipboardData(text: name));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.share)),
      );
    }
  }

  Future<void> _openDirections() async {
    final lat = (_station?['latitude'] as num?)?.toDouble();
    final lng = (_station?['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return;
    final uri = Uri.parse('https://maps.google.com/?q=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _showReviewDialog() async {
    final ratings = <String, int>{
      'quality': 5,
      'service': 5,
      'speed': 5,
      'cleanliness': 5,
      'price': 5,
      'overall': 5,
    };
    final textCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = CarSpaceColors.of(ctx);
        return AlertDialog(
          backgroundColor: colors.card,
          title: Text(AppLocalizations.of(ctx)!.addReview),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...ratings.keys.map((key) {
                  return Row(
                    children: [
                      Expanded(child: Text(key)),
                      DropdownButton<int>(
                        value: ratings[key],
                        items: List.generate(
                          5,
                          (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                        ),
                        onChanged: (v) => ratings[key] = v ?? 5,
                      ),
                    ],
                  );
                }),
                TextField(
                  controller: textCtrl,
                  decoration: InputDecoration(labelText: AppLocalizations.of(ctx)!.comment),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppLocalizations.of(ctx)!.submit)),
          ],
        );
      },
    );
    if (saved != true) return;
    await ref.read(dioProvider).post('/stations/${widget.stationId}/reviews', data: {
      ...ratings,
      if (textCtrl.text.trim().isNotEmpty) 'text': textCtrl.text.trim(),
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);

    if (_loading) {
      return CsScreenScaffold(body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _station == null) {
      return CsScreenScaffold(
        body: Center(child: Text(l10n.error)),
      );
    }

    final prices = (_station!['currentPrices'] as List<dynamic>?) ?? [];
    final reviews = (_station!['reviews'] as List<dynamic>?) ?? [];
    final avgRating = (_station!['avgRating'] as num?)?.toDouble() ?? 0;
    final lat = (_station!['latitude'] as num?)?.toDouble() ?? 0;
    final lng = (_station!['longitude'] as num?)?.toDouble() ?? 0;
    final heroPrice = prices.isNotEmpty ? '${(prices.first as Map)['price']} AMD' : null;
    final fuelCodes = prices
        .map((p) => (p as Map<String, dynamic>)['fuelType']?['code']?.toString())
        .whereType<String>()
        .toList();

    return CsScreenScaffold(
      body: Stack(
        children: [
          Column(
            children: [
              CsHeroMap(
                latitude: lat,
                longitude: lng,
                priceLabel: heroPrice,
              ),
              CsBackHeader(
                title: _station!['name'] as String,
                subtitle: _station!['brand']?.toString(),
                onBack: () => context.pop(),
                actions: [
                  IconButton(onPressed: _shareStation, icon: Icon(Symbols.ios_share, color: colors.ink)),
                  if (auth.isAuthenticated)
                    IconButton(
                      onPressed: _toggleFavorite,
                      icon: Icon(
                        Symbols.favorite,
                        color: colors.fav,
                        fill: _isFavorite ? 1 : 0,
                      ),
                    ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  children: [
                    Text(_station!['address'] as String, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Symbols.star, size: 18, color: colors.amber, fill: 1),
                        const SizedBox(width: 4),
                        Text('${avgRating.toStringAsFixed(1)} · ${l10n.reviewsCount(reviews.length)}'),
                        const SizedBox(width: 16),
                        Icon(Symbols.schedule, size: 16, color: colors.sub),
                        const SizedBox(width: 4),
                        Text('24/7', style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...fuelCodes.map(
                          (code) => Chip(
                            label: Text(code),
                            backgroundColor: colors.primaryContainer,
                            side: BorderSide(color: colors.primary.withValues(alpha: 0.3)),
                            labelStyle: TextStyle(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(l10n.carWash),
                          backgroundColor: colors.chip,
                          side: BorderSide(color: colors.line),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _openDirections,
                        icon: const Icon(Symbols.directions),
                        label: Text(l10n.buildRoute),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(l10n.prices, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...prices.map((p) {
                      final price = p as Map<String, dynamic>;
                      final priceId = price['id']?.toString();
                      final isStale = price['isStale'] == true || price['trustStatus'] == 'STALE';
                      final trustScore = (price['trustScore'] as num?)?.toInt();
                      return CsPriceRow(
                        fuelCode: price['fuelType']?['code']?.toString() ?? '',
                        priceText: '${price['price']} AMD',
                        isStale: isStale,
                        staleLabel: l10n.stalePrice,
                        freshLabel: l10n.freshPrice,
                        trustScore: trustScore,
                        onConfirm: auth.isAuthenticated && priceId != null
                            ? () => _confirmPrice(priceId)
                            : null,
                        confirmLabel: auth.isAuthenticated ? l10n.confirmPrice : null,
                      );
                    }),
                    const SizedBox(height: 24),
                    Text(l10n.reviews, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (reviews.isEmpty)
                      Text(l10n.noReviews, style: theme.textTheme.bodySmall)
                    else
                      ...reviews.map((r) {
                        final review = r as Map<String, dynamic>;
                        final user = review['user'] as Map<String, dynamic>?;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.line),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      user?['displayName']?.toString() ?? 'User',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  Icon(Symbols.star, size: 16, color: colors.amber, fill: 1),
                                  Text(' ${review['overall']}/5'),
                                ],
                              ),
                              if (review['text'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(review['text'].toString(), style: theme.textTheme.bodySmall),
                                ),
                            ],
                          ),
                        );
                      }),
                    if (!auth.isGuest && auth.isAuthenticated)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton.icon(
                          onPressed: _showReviewDialog,
                          icon: const Icon(Symbols.rate_review),
                          label: Text(l10n.addReview),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CsStickyActionBar(
            showFavorite: auth.isAuthenticated,
            isFavorite: _isFavorite,
            onFavorite: auth.isAuthenticated ? _toggleFavorite : null,
            onDirections: _openDirections,
            primaryLabel: l10n.updatePrice,
            onPrimary: auth.isGuest
                ? () => context.go('/login')
                : () async {
                    final updated = await context.push<bool>(
                      '/stations/${widget.stationId}/update-price',
                    );
                    if (updated == true) _load();
                  },
            ),
          ),
        ],
      ),
    );
  }
}
