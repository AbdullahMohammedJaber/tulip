import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/core/widgets/directional_arrow_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Arrow that drifts forward and back to hint "there's more".
class _NudgingArrow extends StatelessWidget {
  final Color color;

  const _NudgingArrow({required this.color});

  @override
  Widget build(BuildContext context) {
    final arrow = DirectionalNextIcon(color: color, size: 11);
    if (AppDesign.reduceMotion(context)) return arrow;
    final forward =
        Directionality.of(context) == TextDirection.rtl ? -3.0 : 3.0;
    return arrow
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveX(
          begin: 0,
          end: forward,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
        );
  }
}

/// Section title at the start edge with an optional text action at the end
/// edge. Follows the ambient text direction, so it mirrors in Arabic.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppDesign.accentText(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDesign.gutter),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 22,
            decoration: BoxDecoration(
              gradient: AppDesign.brandGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppDesign.strongText(context),
                  fontSize: 19,
                  height: 1.3,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            Material(
              color: AppDesign.softSurface(context),
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAction,
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        actionLabel!,
                        style: TextStyle(
                          color: accent,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      _NudgingArrow(color: accent),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Title + subtitle + result count above product/category listings.
class ListingHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? countLabel;

  const ListingHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.countLabel,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppDesign.mutedText(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 22,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: AppDesign.strongText(context),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 14, height: 1.45, color: muted),
        ),
        if (countLabel != null) ...[
          const SizedBox(height: 12),
          Text(
            countLabel!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: muted,
            ),
          ),
        ],
      ],
    );
  }
}
