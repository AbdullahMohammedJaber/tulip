import 'package:tulip/core/widgets/app_design.dart';
import 'package:tulip/screen/widget/item_product.dart';
import 'package:tulip/utils/services/grid_view_custom.dart';
import 'package:flutter/material.dart';

class AppShimmer extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const AppShimmer({super.key, required this.child, this.enabled = true});

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final isDark = AppDesign.isDark(context);
    final baseColor =
        isDark ? const Color(0xff1F242D) : const Color(0xffE9ECF1);
    final highlightColor =
        isDark ? const Color(0xff2A303A) : const Color(0xffF6F7F9);

    // Static placeholder when the OS asks for reduced motion.
    if (MediaQuery.maybeDisableAnimationsOf(context) == true) {
      return ColorFiltered(
        colorFilter: ColorFilter.mode(baseColor, BlendMode.srcATop),
        child: widget.child,
      );
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.1, 0.5, 0.9],
                transform: _SlidingGradientTransform(
                  slidePercent: _controller.value,
                ),
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcATop,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      bounds.width * (slidePercent * 2 - 1),
      0,
      0,
    );
  }
}

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              borderRadius ?? BorderRadius.circular(AppDesign.radiusSm),
        ),
      ),
    );
  }
}

class ProductGridShimmer extends StatelessWidget {
  final int itemCount;

  const ProductGridShimmer({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppDesign.gutter),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
            crossAxisCount: 2,
            mainAxisSpacing: AppDesign.space12,
            crossAxisSpacing: AppDesign.space12,
            height: kProductGridCellHeight,
          ),
      itemBuilder: (_, __) {
        return ShimmerBox(
          width: double.infinity,
          height: double.infinity,
          borderRadius: BorderRadius.circular(AppDesign.radiusLg),
        );
      },
    );
  }
}

class ListTileShimmer extends StatelessWidget {
  final int itemCount;

  const ListTileShimmer({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppDesign.gutter),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: AppDesign.space12),
      itemBuilder:
          (_, __) => ShimmerBox(
            width: double.infinity,
            height: 92,
            borderRadius: BorderRadius.circular(AppDesign.radiusLg),
          ),
    );
  }
}
