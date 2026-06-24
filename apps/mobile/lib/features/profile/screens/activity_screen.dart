import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/carspace_colors.dart';
import '../../../core/widgets/cs_back_header.dart';
import '../../../core/widgets/cs_screen_scaffold.dart';
import '../../../core/widgets/cs_trust_ring.dart';
import '../../../l10n/app_localizations.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  Map<String, dynamic>? _data;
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
      final response = await ref.read(dioProvider).get('/activity/center');
      if (mounted) {
        setState(() {
          _data = response.data as Map<String, dynamic>;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'error';
          _loading = false;
        });
      }
    }
  }

  String _achievementTitle(Map<String, dynamic> achievement, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;
    return switch (locale) {
      'ru' => achievement['titleRu']?.toString() ?? achievement['titleEn']?.toString() ?? 'Achievement',
      'hy' => achievement['titleHy']?.toString() ?? achievement['titleEn']?.toString() ?? 'Achievement',
      _ => achievement['titleEn']?.toString() ?? 'Achievement',
    };
  }

  String? _achievementDescription(Map<String, dynamic> achievement) {
    final locale = Localizations.localeOf(context).languageCode;
    return switch (locale) {
      'ru' => achievement['descriptionRu']?.toString() ?? achievement['descriptionEn']?.toString(),
      'hy' => achievement['descriptionHy']?.toString() ?? achievement['descriptionEn']?.toString(),
      _ => achievement['descriptionEn']?.toString(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);

    return CsScreenScaffold(
      body: Column(
        children: [
          CsBackHeader(title: l10n.activityCenter),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.error),
                            const SizedBox(height: 12),
                            FilledButton(onPressed: _load, child: Text(l10n.retry)),
                          ],
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Center(
                            child: CsTrustRing(
                              score: (_data!['trustScore'] as num?)?.toInt() ?? 0,
                              maxScore: 100,
                              label: l10n.trustScore,
                              badge: _data!['badge']?.toString() ?? l10n.contributorBadge,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              _StatCard(
                                icon: Symbols.edit_location_alt,
                                value: '${_data!['stats']?['priceUpdates'] ?? 0}',
                                label: l10n.priceUpdates,
                                colors: colors,
                                theme: theme,
                              ),
                              const SizedBox(width: 10),
                              _StatCard(
                                icon: Symbols.local_gas_station,
                                value: '${_data!['stats']?['fuelEntries'] ?? 0}',
                                label: l10n.fuelEntries,
                                colors: colors,
                                theme: theme,
                              ),
                              const SizedBox(width: 10),
                              _StatCard(
                                icon: Symbols.star,
                                value: '${_data!['stats']?['reviews'] ?? 0}',
                                label: l10n.reviews,
                                colors: colors,
                                theme: theme,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(Symbols.emoji_events, color: colors.onPrimaryContainer),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.nextAchievement,
                                    style: theme.textTheme.titleSmall?.copyWith(color: colors.onPrimaryContainer),
                                  ),
                                ),
                                Icon(Symbols.bolt, color: colors.onPrimaryContainer, size: 18),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(l10n.recentAchievements, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 12),
                          if (_data!['recentAchievements'] is List)
                            ...(_data!['recentAchievements'] as List).map((a) {
                              final ach = a as Map<String, dynamic>;
                              final achievement = ach['achievement'] as Map<String, dynamic>? ?? {};
                              final description = _achievementDescription(achievement);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: colors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: colors.line),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: colors.amber.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(Symbols.military_tech, color: colors.amber),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _achievementTitle(achievement, l10n),
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          if (description != null)
                                            Text(description, style: theme.textTheme.bodySmall),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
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
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.line),
        ),
        child: Column(
          children: [
            Icon(icon, color: colors.primary, size: 22),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleMedium),
            Text(label, style: theme.textTheme.labelSmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
