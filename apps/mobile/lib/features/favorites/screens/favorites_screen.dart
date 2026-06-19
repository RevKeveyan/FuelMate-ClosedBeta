import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_provider.dart';
import '../../../l10n/app_localizations.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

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
        _items = (response.data as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _remove(String stationId) async {
    await ref.read(dioProvider).delete('/favorites/stations/$stationId');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(child: Text(l10n.noFavorites))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (_, i) {
                    final fav = _items[i];
                    final station = fav['station'] as Map<String, dynamic>? ?? fav;
                    final id = station['id']?.toString() ?? fav['stationId']?.toString() ?? '';
                    return ListTile(
                      title: Text(station['name']?.toString() ?? ''),
                      subtitle: Text(station['address']?.toString() ?? ''),
                      onTap: () => context.push('/stations/$id'),
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () => _remove(id),
                      ),
                    );
                  },
                ),
    );
  }
}
