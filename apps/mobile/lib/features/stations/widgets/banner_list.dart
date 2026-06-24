import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class BannerList extends StatelessWidget {
  const BannerList({
    super.key,
    required this.banners,
    required this.onDismiss,
  });

  final List<Map<String, dynamic>> banners;
  final ValueChanged<int> onDismiss;

  static String bannerKey(Map<String, dynamic> banner) {
    final type = banner['type']?.toString() ?? 'unknown';
    final data = banner['data'];
    if (data is Map<String, dynamic>) {
      final stationId = data['stationId'];
      if (stationId != null) return '$type:$stationId';
      final achievementId = data['achievementId'];
      if (achievementId != null) return '$type:$achievementId';
    }
    return type;
  }

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(banners.length, (index) {
        final banner = banners[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onVerticalDragEnd: (details) {
              if (details.primaryVelocity != null && details.primaryVelocity! < -300) {
                onDismiss(index);
              }
            },
            child: Dismissible(
              key: ValueKey(bannerKey(banner)),
              direction: DismissDirection.horizontal,
              onDismissed: (_) => onDismiss(index),
              background: _dismissBackground(theme, Alignment.centerLeft),
              secondaryBackground: _dismissBackground(theme, Alignment.centerRight),
              child: Stack(
              clipBehavior: Clip.none,
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 8, 48, 8),
                    leading: const Icon(Icons.campaign_outlined),
                    title: Text(banner['title']?.toString() ?? ''),
                    subtitle: Text(banner['message']?.toString() ?? ''),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    tooltip: l10n.dismissBanner,
                    onPressed: () => onDismiss(index),
                    icon: const Icon(Icons.close, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            ),
          ),
        );
      }),
    );
  }

  Widget _dismissBackground(ThemeData theme, Alignment alignment) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.close, color: theme.colorScheme.onErrorContainer),
    );
  }
}
