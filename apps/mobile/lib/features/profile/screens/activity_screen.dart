import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_provider.dart';
import '../../../l10n/app_localizations.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ref.read(dioProvider).get('/activity/center');
      if (mounted) setState(() => _data = response.data as Map<String, dynamic>);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.activityCenter)),
      body: _data == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(child: ListTile(title: Text(l10n.trustScore), trailing: Text('${_data!['trustScore'] ?? 0}'))),
                Card(child: ListTile(title: Text(l10n.priceUpdates), trailing: Text('${_data!['stats']?['priceUpdates'] ?? 0}'))),
                Card(child: ListTile(title: Text(l10n.fuelEntries), trailing: Text('${_data!['stats']?['fuelEntries'] ?? 0}'))),
                Card(child: ListTile(title: Text(l10n.reviews), trailing: Text('${_data!['stats']?['reviews'] ?? 0}'))),
                if (_data!['recentAchievements'] is List)
                  ...(_data!['recentAchievements'] as List).map((a) {
                    final ach = a as Map<String, dynamic>;
                    final achievement = ach['achievement'] as Map<String, dynamic>? ?? {};
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.emoji_events),
                        title: Text(achievement['titleEn']?.toString() ?? 'Achievement'),
                        subtitle: Text(achievement['descriptionEn']?.toString() ?? ''),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
