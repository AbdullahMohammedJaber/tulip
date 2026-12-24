import 'package:tulip/core/models/category_model.dart';
import 'package:tulip/core/widgets/app_design.dart';
import 'package:flutter/material.dart';

/// A single line-icon per category instead of a busy full-color logo, which
/// keeps the catalog calm and consistent.
IconData categoryIconData(String categoryId) {
  switch (categoryId) {
    case 'beauty':
      return Icons.spa_outlined;
    case 'home_garden':
      return Icons.yard_outlined;
    case 'clothing':
      return Icons.checkroom_outlined;
    case 'electronic':
      return Icons.devices_other_outlined;
    case 'footwear':
      return Icons.ice_skating_outlined;
    case 'photography':
      return Icons.photo_camera_outlined;
    default:
      return Icons.category_outlined;
  }
}

class CategoryIcon extends StatelessWidget {
  final CategoryModel category;
  final double size;

  const CategoryIcon({super.key, required this.category, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final tint = AppDesign.accentText(context);
    final fallback = Icon(
      categoryIconData(category.id),
      size: size * .48,
      color: tint,
    );

    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: AppDesign.softSurface(context),
        borderRadius: BorderRadius.circular(size * .28),
      ),
      alignment: Alignment.center,
      child:
          category.hasNetworkIcon
              ? Padding(
                padding: EdgeInsets.all(size * .18),
                child: Image.network(
                  category.iconAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => fallback,
                ),
              )
              : fallback,
    );
  }
}
