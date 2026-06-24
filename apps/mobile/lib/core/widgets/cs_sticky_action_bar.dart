import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/carspace_colors.dart';

class CsStickyActionBar extends StatelessWidget {
  const CsStickyActionBar({
    super.key,
    this.onFavorite,
    this.isFavorite = false,
    this.showFavorite = true,
    required this.onDirections,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final VoidCallback? onFavorite;
  final bool isFavorite;
  final bool showFavorite;
  final VoidCallback onDirections;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: colors.sheet,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (showFavorite && onFavorite != null)
              IconButton(
                onPressed: onFavorite,
                icon: Icon(Symbols.favorite, color: colors.fav, fill: isFavorite ? 1 : 0),
              ),
            IconButton(
              onPressed: onDirections,
              icon: Icon(Symbols.directions, color: colors.accent),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: onPrimary,
                child: Text(primaryLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
