import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';

/// Grab handle at the top of draggable bottom sheets.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppDesign.borderColor(context),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
