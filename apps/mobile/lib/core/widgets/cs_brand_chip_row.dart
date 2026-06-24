import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

class CsBrandChipRow extends StatelessWidget {
  const CsBrandChipRow({
    super.key,
    required this.allLabel,
    required this.selectedBrand,
    required this.onAllTap,
    this.onClearBrand,
  });

  final String allLabel;
  final String? selectedBrand;
  final VoidCallback onAllTap;
  final VoidCallback? onClearBrand;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    return Wrap(
      spacing: 8,
      children: [
        _BrandChip(
          label: allLabel,
          selected: selectedBrand == null,
          colors: colors,
          onTap: onAllTap,
        ),
        if (selectedBrand != null)
          _BrandChip(
            label: selectedBrand!,
            selected: true,
            colors: colors,
            onTap: () {},
            onDelete: onClearBrand,
          ),
      ],
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
    this.onDelete,
  });

  final String label;
  final bool selected;
  final CarSpaceColors colors;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      onDeleted: onDelete,
      backgroundColor: colors.chip,
      selectedColor: colors.primaryContainer,
      side: BorderSide(color: selected ? colors.primary : colors.line),
      labelStyle: TextStyle(
        color: selected ? colors.onPrimaryContainer : colors.ink,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }
}
