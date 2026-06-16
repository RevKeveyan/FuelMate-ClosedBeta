import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_provider.dart';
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
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await ref.read(dioProvider).get('/stations/${widget.stationId}');
      setState(() {
        _station = response.data as Map<String, dynamic>;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);

    if (_loading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _station == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.error)),
      );
    }

    final prices = (_station!['currentPrices'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(_station!['name'] as String)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_station!['address'] as String, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text('Prices', style: Theme.of(context).textTheme.titleMedium),
          ...prices.map((p) {
            final price = p as Map<String, dynamic>;
            return ListTile(
              title: Text(price['fuelType']?['code']?.toString() ?? ''),
              subtitle: Text('${price['status']}'),
              trailing: Text('${price['price']} AMD'),
            );
          }),
          const SizedBox(height: 16),
          if (!auth.isGuest && auth.isAuthenticated)
            FilledButton(
              onPressed: () => context.push('/stations/${widget.stationId}/update-price'),
              child: Text(l10n.updatePrice),
            ),
        ],
      ),
    );
  }
}
