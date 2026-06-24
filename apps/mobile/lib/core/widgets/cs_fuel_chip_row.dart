import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

IconData fuelIconForCode(String code) {
  final upper = code.toUpperCase();
  if (upper.contains('EV') || upper.contains('ELECTRIC')) return Symbols.ev_station;
  if (upper.contains('CNG') || upper.contains('METHANE') || upper == 'AIR') return Symbols.air;
  if (upper.contains('LPG') || upper.contains('GAS')) return Symbols.local_fire_department;
  if (upper.contains('DIESEL')) return Symbols.local_shipping;
  return Symbols.local_gas_station;
}

class CsFuelChipRow extends StatelessWidget {
  const CsFuelChipRow({
    super.key,
    required this.allLabel,
    required this.fuelCodes,
    this.selectedCode,
    required this.onSelected,
    this.showAllChip = true,
    this.onCard = false,
  });

  final String allLabel;
  final List<String> fuelCodes;
  final String? selectedCode;
  final ValueChanged<String?> onSelected;
  final bool showAllChip;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (showAllChip)
            _Chip(
              label: allLabel,
              icon: Symbols.grid_view,
              selected: selectedCode == null,
              colors: colors,
              theme: theme,
              onCard: onCard,
              onTap: () => onSelected(null),
            ),
          ...fuelCodes.map(
            (code) => _Chip(
              label: code,
              icon: fuelIconForCode(code),
              selected: selectedCode == code,
              colors: colors,
              theme: theme,
              onCard: onCard,
              onTap: () => onSelected(code),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.colors,
    required this.theme,
    required this.onTap,
    this.onCard = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final CarSpaceColors colors;
  final ThemeData theme;
  final VoidCallback onTap;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? colors.primary : (onCard ? colors.card : colors.chip);
    final fg = selected ? Colors.white : colors.ink;
    final iconColor = selected ? Colors.white : colors.sub;
    final borderColor = selected ? colors.primary : colors.line;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        elevation: onCard && !selected ? 1 : 0,
        shadowColor: colors.shadow.withValues(alpha: 0.15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: iconColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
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
