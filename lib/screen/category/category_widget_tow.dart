// ignore_for_file: deprecated_member_use

import 'package:tulip/core/localization/app_localizations.dart';
import 'package:tulip/core/models/category_model.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:tulip/screen/product/all_product.dart';
import 'package:tulip/screen/widget/category_icon.dart';
import 'package:tulip/utils/services/const.dart';
import 'package:tulip/utils/services/defulat_text.dart';
import 'package:tulip/utils/theme/color_manager.dart';
import 'package:flutter/material.dart';

class CategoryWidgetTow extends StatelessWidget {
  final List<CategoryModel> categories;

  const CategoryWidgetTow({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: wi,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            DefaultText(
              context.tr('top_categories'),
              color: ColorManager.primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            SizedBox(height: 3),
            DefaultText(
              context.tr('product_categories'),
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
            SizedBox(height: hi * 0.01),
            SizedBox(
              height: 116,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,

                itemBuilder: (context, index) {
                  final category = categories[index];
                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 180 + index * 40),
                    tween: Tween(begin: 0, end: 1),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(12 * (1 - value), 0),
                          child: child,
                        ),
                      );
                    },
                    child: GestureDetector(
                      onTap: () {
                        ToWithFade(
                          AppRoutes.allProduct,
                          arguments: AllProductScreenArgs(
                            categoryId: category.id,
                          ),
                        );
                      },
                      child: Card(
                        elevation: 0,
                        color: Theme.of(context).cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withValues(alpha: .34),
                          ),
                        ),
                        child: SizedBox(
                          width: 106,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            child: Column(
                              children: [
                                CategoryIcon(category: category, size: 40),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      category.localizedName(
                                        context.locale.languageCode,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.visible,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(
                                        fontSize: 10.5,
                                        color:
                                            Theme.of(
                                              context,
                                            ).textTheme.bodyMedium?.color,
                                        height: 1.08,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return const SizedBox(width: 10);
                },
                itemCount: categories.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
