import 'package:flutter/material.dart';
import '../theme/carspace_colors.dart';

class CsScreenScaffold extends StatelessWidget {
  const CsScreenScaffold({
    super.key,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.extendBody = false,
  });

  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    final colors = CarSpaceColors.of(context);
    return Scaffold(
      backgroundColor: colors.app,
      extendBody: extendBody,
      body: body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
