import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        children: [
          if (auth.isGuest)
            ListTile(
              title: Text(l10n.guestMode),
              trailing: const Icon(Icons.person_outline),
            ),
          ListTile(
            title: Text(l10n.fuelJournal),
            onTap: () => context.push('/fuel-journal'),
          ),
          ListTile(
            title: Text(l10n.myCar),
            onTap: () => context.push('/cars'),
          ),
          ListTile(
            title: Text(l10n.statistics),
            onTap: () => context.push('/statistics'),
          ),
          ListTile(
            title: Text(l10n.activityCenter),
            onTap: () => context.push('/activity'),
          ),
          ListTile(
            title: Text(l10n.favorites),
            onTap: () => context.push('/favorites'),
          ),
          ListTile(
            title: Text(l10n.settings),
            onTap: () => context.push('/settings'),
          ),
          if (auth.isAuthenticated)
            ListTile(
              title: Text(l10n.logout),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
        ],
      ),
    );
  }
}

class FuelJournalScreen extends ConsumerWidget {
  const FuelJournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.fuelJournal)),
      body: const Center(child: Text('Fuel journal entries')),
    );
  }
}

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
      setState(() => _data = response.data as Map<String, dynamic>);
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
                Text('Trust: ${_data!['trustScore']}'),
                Text('Price updates: ${_data!['stats']?['priceUpdates']}'),
                Text('Fuel entries: ${_data!['stats']?['fuelEntries']}'),
              ],
            ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: const Center(child: Text('Banner & notification settings')),
    );
  }
}
