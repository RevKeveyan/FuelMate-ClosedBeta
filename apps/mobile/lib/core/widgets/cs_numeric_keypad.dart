import 'package:flutter/material.dart';
import '../theme/carspace_colors.dart';
import '../theme/carspace_typography.dart';

class CsNumericKeypad extends StatelessWidget {
  const CsNumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onDecimal,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onDecimal;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];
    return Column(
      children: keys.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: row.map((key) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        if (key == '⌫') {
                          onBackspace();
                        } else if (key == '.') {
                          onDecimal?.call();
                        } else {
                          onDigit(key);
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.line),
                        ),
                        child: Text(
                          key,
                          style: CarSpaceTypography.priceStyle(colors, size: 22),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
