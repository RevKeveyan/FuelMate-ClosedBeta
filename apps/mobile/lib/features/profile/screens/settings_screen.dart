import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/theme/locale_provider.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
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
    try {
      await ref.read(dioProvider).patch('/banners/settings', data: {key: value});
      setState(() => _bannerSettings = {...?_bannerSettings, key: value});
    } catch (_) {
      setState(() => _bannerSettings = {...?_bannerSettings, key: value});
    }
  }

  Future<void> _updateNotification(String key, bool value) async {
    try {
      await ref.read(dioProvider).patch('/notification-settings', data: {key: value});
      setState(() => _notificationSettings = {...?_notificationSettings, key: value});
    } catch (_) {
      setState(() => _notificationSettings = {...?_notificationSettings, key: value});
    }
  }

  void _showLanguagePicker() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('English'),
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('en'));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('Русский'),
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('ru'));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('Հայերեն'),
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('hy'));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: Text(l10n.themeAuto),
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(null);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openPrivacy() async {
    final uri = Uri.parse('https://carspace.app/privacy');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    final themePref = ref.watch(themeModeProvider);

    if (_loading) {
      return CsScreenScaffold(body: const Center(child: CircularProgressIndicator()));
    }

    return CsScreenScaffold(
      body: Column(
        children: [
          CsBackHeader(title: l10n.settings),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionTitle(icon: Symbols.palette, title: l10n.appearance, colors: colors, theme: theme),
                _ThemeSelector(
                  current: themePref,
                  l10n: l10n,
                  colors: colors,
                  onChanged: (pref) => ref.read(themeModeProvider.notifier).setPreference(pref),
                ),
                _SettingsTile(
                  icon: Symbols.translate,
                  title: l10n.language,
                  colors: colors,
                  theme: theme,
                  onTap: _showLanguagePicker,
                ),
                _SettingsTile(
                  icon: Symbols.straighten,
                  title: l10n.units,
                  colors: colors,
                  theme: theme,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.unitsComingSoon)),
                    );
                  },
                ),
                const SizedBox(height: 20),
                _SectionTitle(icon: Symbols.campaign, title: l10n.bannerSettings, colors: colors, theme: theme),
                _ToggleTile(
                  icon: Symbols.lightbulb,
                  title: l10n.usefulBanners,
                  value: _bannerSettings?['usefulBanners'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateBanner('usefulBanners', v),
                ),
                _ToggleTile(
                  icon: Symbols.sell,
                  title: l10n.bestPriceBanners,
                  value: _bannerSettings?['bestPriceBanners'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateBanner('bestPriceBanners', v),
                ),
                _ToggleTile(
                  icon: Symbols.savings,
                  title: l10n.savingsBanners,
                  value: _bannerSettings?['savingsBanners'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateBanner('savingsBanners', v),
                ),
                _ToggleTile(
                  icon: Symbols.emoji_events,
                  title: l10n.achievementBanners,
                  value: _bannerSettings?['achievementBanners'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateBanner('achievementBanners', v),
                ),
                const SizedBox(height: 20),
                _SectionTitle(icon: Symbols.notifications, title: l10n.notificationSettings, colors: colors, theme: theme),
                _ToggleTile(
                  icon: Symbols.trending_down,
                  title: l10n.priceChanged,
                  value: _notificationSettings?['priceChanged'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateNotification('priceChanged', v),
                ),
                _ToggleTile(
                  icon: Symbols.check_circle,
                  title: l10n.priceConfirmed,
                  value: _notificationSettings?['priceConfirmed'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateNotification('priceConfirmed', v),
                ),
                _ToggleTile(
                  icon: Symbols.cancel,
                  title: l10n.priceRejected,
                  value: _notificationSettings?['priceRejected'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateNotification('priceRejected', v),
                ),
                _ToggleTile(
                  icon: Symbols.workspace_premium,
                  title: l10n.achievement,
                  value: _notificationSettings?['achievement'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateNotification('achievement', v),
                ),
                _ToggleTile(
                  icon: Symbols.notifications,
                  title: l10n.systemNotifications,
                  value: _notificationSettings?['system'] as bool? ?? true,
                  colors: colors,
                  onChanged: (v) => _updateNotification('system', v),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Symbols.open_in_new, color: colors.accent),
                  title: Text(l10n.privacyPolicy, style: theme.textTheme.titleSmall),
                  trailing: Icon(Symbols.chevron_right, color: colors.sub),
                  onTap: _openPrivacy,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.colors,
    required this.theme,
  });

  final IconData icon;
  final String title;
  final CarSpaceColors colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Text(title, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({
    required this.current,
    required this.l10n,
    required this.colors,
    required this.onChanged,
  });

  final CarSpaceThemePreference current;
  final AppLocalizations l10n;
  final CarSpaceColors colors;
  final ValueChanged<CarSpaceThemePreference> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          _ThemeChip(
            icon: Symbols.light_mode,
            label: l10n.themeLight,
            selected: current == CarSpaceThemePreference.light,
            colors: colors,
            onTap: () => onChanged(CarSpaceThemePreference.light),
          ),
          _ThemeChip(
            icon: Symbols.dark_mode,
            label: l10n.themeDark,
            selected: current == CarSpaceThemePreference.dark,
            colors: colors,
            onTap: () => onChanged(CarSpaceThemePreference.dark),
          ),
          _ThemeChip(
            icon: Symbols.brightness_auto,
            label: l10n.themeAuto,
            selected: current == CarSpaceThemePreference.system,
            colors: colors,
            onTap: () => onChanged(CarSpaceThemePreference.system),
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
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
    return Expanded(
      child: Material(
        color: selected ? colors.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Icon(icon, size: 18, color: selected ? colors.onPrimaryContainer : colors.sub),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.onPrimaryContainer : colors.sub,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.colors,
    required this.theme,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final CarSpaceColors colors;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: ListTile(
        leading: Icon(icon, color: colors.primary),
        title: Text(title, style: theme.textTheme.titleSmall),
        trailing: Icon(Symbols.chevron_right, color: colors.sub),
        onTap: onTap,
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.colors,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final CarSpaceColors colors;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.line),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: colors.primary),
        title: Text(title),
        value: value,
        activeColor: colors.primary,
        onChanged: onChanged,
      ),
    );
  }
}
