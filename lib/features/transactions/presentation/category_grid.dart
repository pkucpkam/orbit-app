import 'package:flutter/material.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/data/models/category.dart';

/// Lưới danh mục tròn, bốn cột.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  static const int _columns = 4;

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth / _columns).floorToDouble();
        return Wrap(
          runSpacing: AppTokens.space8,
          children: <Widget>[
            for (final category in categories)
              SizedBox(
                width: itemWidth,
                child: _CategoryItem(
                  category: category,
                  isSelected: category.id == selectedId,
                  onTap: () => onSelected(category.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        onTap: onTap,
        child: Column(
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2.5,
                  color: isSelected
                      ? AppTokens.signalOrange
                      : Colors.transparent,
                ),
              ),
              child: CategoryAvatar(
                iconName: category.icon,
                colorToken: category.colorToken,
                size: 44.0,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: isSelected
                    ? AppTokens.weightBold
                    : AppTokens.weightRegular,
                color: AppTokens.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
