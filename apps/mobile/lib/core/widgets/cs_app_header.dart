import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

class CsAppHeader extends StatelessWidget {
  const CsAppHeader({
    super.key,
    required this.location,
    this.onSearchTap,
    this.onTogglePanel,
    this.panelOpen = true,
  });

  final String location;
  final VoidCallback? onSearchTap;
  final VoidCallback? onTogglePanel;
  final bool panelOpen;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/logo/carspace-logo.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Symbols.directions_car, color: Colors.white, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              RichText(
                text: TextSpan(
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  children: [
                    const TextSpan(text: 'Car'),
                    TextSpan(text: 'Space', style: TextStyle(color: colors.primary)),
                  ],
                ),
              ),
              const Spacer(),
              if (onSearchTap != null)
                IconButton(
                  onPressed: onSearchTap,
                  icon: Icon(Symbols.search, color: colors.ink, size: 24),
                  visualDensity: VisualDensity.compact,
                ),
              if (onTogglePanel != null)
                Material(
                  color: panelOpen ? colors.primary : colors.card,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onTogglePanel,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: panelOpen ? colors.primary : colors.line,
                        ),
                      ),
                      child: Icon(
                        Symbols.view_list,
                        size: 22,
                        color: panelOpen ? Colors.white : colors.ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Symbols.location_on, size: 14, color: colors.primary),
              const SizedBox(width: 4),
              Text(
                location,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
