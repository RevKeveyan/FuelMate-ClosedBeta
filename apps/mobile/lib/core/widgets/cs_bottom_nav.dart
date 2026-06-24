import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

class CsBottomNav extends StatelessWidget {
  const CsBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.mapLabel,
    required this.profileLabel,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;
  final String mapLabel;
  final String profileLabel;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: colors.sheet,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(
              icon: Symbols.map,
              label: mapLabel,
              selected: selectedIndex == 0,
              colors: colors,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Symbols.person,
              label: profileLabel,
              selected: selectedIndex == 1,
              colors: colors,
              onTap: () => onTap(1),
              filled: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final CarSpaceColors colors;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = selected ? colors.primary : colors.sub;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
              fill: filled && selected ? 1 : 0,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
