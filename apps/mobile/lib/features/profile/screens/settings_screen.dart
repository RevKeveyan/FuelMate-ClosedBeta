import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_provider.dart';
import '../../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Map<String, dynamic>? _bannerSettings;
  Map<String, dynamic>? _notificationSettings;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ref.read(dioProvider).get('/users/me');
      final data = response.data as Map<String, dynamic>;
      setState(() {
        _bannerSettings = data['bannerSettings'] as Map<String, dynamic>? ?? {};
        _notificationSettings = data['notificationSettings'] as Map<String, dynamic>? ?? {};
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateBanner(String key, bool value) async {
    await ref.read(dioProvider).patch('/banners/settings', data: {key: value});
    setState(() => _bannerSettings = {...?_bannerSettings, key: value});
  }

  Future<void> _updateNotification(String key, bool value) async {
    await ref.read(dioProvider).patch('/notification-settings', data: {key: value});
    setState(() => _notificationSettings = {...?_notificationSettings, key: value});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) {
      return Scaffold(appBar: AppBar(title: Text(l10n.settings)), body: const Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(title: Text(l10n.bannerSettings, style: Theme.of(context).textTheme.titleMedium)),
          SwitchListTile(
            title: Text(l10n.usefulBanners),
            value: _bannerSettings?['usefulBanners'] as bool? ?? true,
            onChanged: (v) => _updateBanner('usefulBanners', v),
          ),
          SwitchListTile(
            title: Text(l10n.bestPriceBanners),
            value: _bannerSettings?['bestPriceBanners'] as bool? ?? true,
            onChanged: (v) => _updateBanner('bestPriceBanners', v),
          ),
          SwitchListTile(
            title: Text(l10n.savingsBanners),
            value: _bannerSettings?['savingsBanners'] as bool? ?? true,
            onChanged: (v) => _updateBanner('savingsBanners', v),
          ),
          SwitchListTile(
            title: Text(l10n.achievementBanners),
            value: _bannerSettings?['achievementBanners'] as bool? ?? true,
            onChanged: (v) => _updateBanner('achievementBanners', v),
          ),
          const Divider(),
          ListTile(title: Text(l10n.notificationSettings, style: Theme.of(context).textTheme.titleMedium)),
          SwitchListTile(
            title: Text(l10n.priceChanged),
            value: _notificationSettings?['priceChanged'] as bool? ?? true,
            onChanged: (v) => _updateNotification('priceChanged', v),
          ),
          SwitchListTile(
            title: Text(l10n.priceConfirmed),
            value: _notificationSettings?['priceConfirmed'] as bool? ?? true,
            onChanged: (v) => _updateNotification('priceConfirmed', v),
          ),
          SwitchListTile(
            title: Text(l10n.priceRejected),
            value: _notificationSettings?['priceRejected'] as bool? ?? true,
            onChanged: (v) => _updateNotification('priceRejected', v),
          ),
          SwitchListTile(
            title: Text(l10n.achievement),
            value: _notificationSettings?['achievement'] as bool? ?? true,
            onChanged: (v) => _updateNotification('achievement', v),
          ),
        ],
      ),
    );
  }
}
