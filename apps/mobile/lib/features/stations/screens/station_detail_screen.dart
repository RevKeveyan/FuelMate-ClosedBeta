import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/perf/perf_tracker.dart';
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
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.addReview),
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
                      items: List.generate(5, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
                      onChanged: (v) => ratings[key] = v ?? 5,
                    ),
                  ],
                );
              }),
              TextField(controller: textCtrl, decoration: const InputDecoration(labelText: 'Comment'), maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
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

    if (_loading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _station == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.error)));
    }

    final prices = (_station!['currentPrices'] as List<dynamic>?) ?? [];
    final reviews = (_station!['reviews'] as List<dynamic>?) ?? [];
    final avgRating = (_station!['avgRating'] as num?)?.toDouble() ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_station!['name'] as String),
        actions: [
          if (auth.isAuthenticated)
            IconButton(
              icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: _isFavorite ? Colors.red : null),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_station!['address'] as String, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              Text(' ${avgRating.toStringAsFixed(1)} (${_station!['reviewCount'] ?? reviews.length})'),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.prices, style: Theme.of(context).textTheme.titleMedium),
          ...prices.map((p) {
            final price = p as Map<String, dynamic>;
            final priceId = price['id']?.toString();
            return ListTile(
              title: Text(price['fuelType']?['code']?.toString() ?? ''),
              subtitle: Text('${price['status']} | ${price['trustStatus'] ?? ''}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${price['price']} AMD', style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (auth.isAuthenticated && priceId != null)
                    TextButton(onPressed: () => _confirmPrice(priceId), child: Text(l10n.confirmPrice)),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          if (!auth.isGuest && auth.isAuthenticated) ...[
            FilledButton(
              onPressed: () async {
                final updated = await context.push<bool>('/stations/${widget.stationId}/update-price');
                if (updated == true) _load();
              },
              child: Text(l10n.updatePrice),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _showReviewDialog, child: Text(l10n.addReview)),
          ],
          const SizedBox(height: 16),
          Text(l10n.reviews, style: Theme.of(context).textTheme.titleMedium),
          if (reviews.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.noReviews))
          else
            ...reviews.map((r) {
              final review = r as Map<String, dynamic>;
              final user = review['user'] as Map<String, dynamic>?;
              return ListTile(
                title: Text(user?['displayName']?.toString() ?? 'User'),
                subtitle: Text(review['text']?.toString() ?? ''),
                trailing: Text('${review['overall']}/5'),
              );
            }),
        ],
      ),
    );
  }
}
