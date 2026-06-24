import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/widgets/cs_banner_card.dart';
import '../../../core/widgets/cs_grouped_menu.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  List<Map<String, dynamic>> _banners = [];
  Map<String, dynamic>? _userStats;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadBanners();
    _loadStats();
    _loadUser();
  }

  Future<void> _loadUser() async {
    if (!ref.read(authProvider).isAuthenticated) return;
    try {
      final response = await ref.read(dioProvider).get('/users/me');
      if (mounted) setState(() => _user = response.data as Map<String, dynamic>);
    } catch (_) {}
  }

  Future<void> _loadBanners() async {
    if (!ref.read(authProvider).isAuthenticated) return;
    try {
      final response = await ref.read(dioProvider).get('/banners/profile');
      if (mounted) {
        setState(() {
          _banners = (response.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _loadStats() async {
    if (!ref.read(authProvider).isAuthenticated) return;
    try {
      final response = await ref.read(dioProvider).get('/activity/center');
      if (mounted) {
        setState(() => _userStats = response.data as Map<String, dynamic>);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final isGuest = !auth.isAuthenticated;
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    final stats = _userStats?['stats'] as Map<String, dynamic>? ?? {};
    final displayName = _user?['displayName']?.toString() ?? _user?['email']?.toString() ?? 'User';
    final avatarUrl = _user?['avatarUrl']?.toString();
    final savings = stats['savingsAmd'];

    return CsScreenScaffold(
      body: ListView(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(l10n.profile, style: theme.textTheme.headlineMedium),
            ),
          ),
          if (_banners.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: CsBannerList(
                banners: _banners,
                onDismiss: (index) => setState(() => _banners.removeAt(index)),
              ),
            ),
          if (isGuest) ...[
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Symbols.person_outline, size: 40, color: colors.onPrimaryContainer),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.guestMode, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => context.go('/login'),
                    icon: const Icon(Symbols.login),
                    label: Text(l10n.loginOrSignUp),
                  ),
                ],
              ),
            ),
            CsGroupedMenu(
              sections: [
                CsMenuSection(
                  title: l10n.preferences,
                  items: [
                    CsMenuItem(
                      icon: Symbols.settings,
                      label: l10n.settings,
                      onTap: () => context.push('/settings'),
                    ),
                    CsMenuItem(
                      icon: Symbols.help_outline,
                      label: l10n.helpAbout,
                      onTap: () => context.push('/settings'),
                    ),
                  ],
                ),
              ],
            ),
          ],
          if (!isGuest) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.line),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: colors.primaryContainer,
                          backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                              ? NetworkImage(avatarUrl)
                              : null,
                          child: avatarUrl == null || avatarUrl.isEmpty
                              ? Icon(Symbols.person, color: colors.onPrimaryContainer, size: 28)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: theme.textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Symbols.verified_user, size: 16, color: colors.primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${l10n.trustScore}: ${_userStats?['trustScore'] ?? 0}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _StatBox(
                          icon: Symbols.local_gas_station,
                          value: '${stats['fuelEntries'] ?? 0}',
                          label: l10n.refuelCount,
                          colors: colors,
                          theme: theme,
                        ),
                        _StatBox(
                          icon: Symbols.savings,
                          value: savings != null ? '$savings AMD' : '—',
                          label: l10n.saved,
                          colors: colors,
                          theme: theme,
                        ),
                        _StatBox(
                          icon: Symbols.edit_location_alt,
                          value: '${stats['priceUpdates'] ?? 0}',
                          label: l10n.updates,
                          colors: colors,
                          theme: theme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CsGroupedMenu(
              sections: [
                CsMenuSection(
                  title: l10n.driving,
                  items: [
                    CsMenuItem(icon: Symbols.menu_book, label: l10n.fuelJournal, onTap: () => context.push('/fuel-journal')),
                    CsMenuItem(icon: Symbols.directions_car, label: l10n.myCar, onTap: () => context.push('/cars')),
                    CsMenuItem(icon: Symbols.bar_chart, label: l10n.statistics, onTap: () => context.push('/statistics')),
                  ],
                ),
                CsMenuSection(
                  title: l10n.account,
                  items: [
                    CsMenuItem(icon: Symbols.notifications, label: l10n.activityCenter, onTap: () => context.push('/activity')),
                    CsMenuItem(icon: Symbols.favorite, label: l10n.favorites, onTap: () => context.push('/favorites')),
                  ],
                ),
                CsMenuSection(
                  title: l10n.preferences,
                  items: [
                    CsMenuItem(icon: Symbols.settings, label: l10n.settings, onTap: () => context.push('/settings')),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
                icon: Icon(Symbols.logout, color: colors.stale),
                label: Text(l10n.logout, style: TextStyle(color: colors.stale)),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Center(
              child: Text(
                l10n.version('0.1.0'),
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
    required this.colors,
    required this.theme,
  });

  final IconData icon;
  final String value;
  final String label;
  final CarSpaceColors colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleSmall),
          Text(label, style: theme.textTheme.labelSmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
