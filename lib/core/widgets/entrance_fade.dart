import 'package:tulip/core/widgets/motion.dart';
import 'package:flutter/material.dart';

/// Staggered entrance for list/grid items. Thin alias over [Reveal] so
/// existing call sites keep working.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;

  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) => Reveal(index: index, child: child);
}
