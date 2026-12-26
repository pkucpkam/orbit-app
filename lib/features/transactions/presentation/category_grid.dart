import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/features/settings/presentation/category_sheet.dart';

/// Lưới danh mục tròn, bốn cột. Ô cuối tạo danh mục mới và chọn luôn, để không
/// phải bỏ dở form rồi vào Cài đặt.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.type,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  static const int _columns = 4;
  static const double _avatarSize = 44.0;

  /// Loại của danh mục sẽ tạo: thu hoặc chi.
  final String type;
  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  Future<void> _create(BuildContext context) async {
    final id = await showAppSheet<String>(context, CategorySheet(type: type));
    if (id != null && context.mounted) onSelected(id);
  }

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
                child: _GridItem(
                  label: category.name,
                  isSelected: category.id == selectedId,
                  onTap: () => onSelected(category.id),
                  avatar: CategoryAvatar(
                    iconName: category.icon,
                    colorToken: category.colorToken,
                    size: _avatarSize,
                  ),
                ),
              ),
            SizedBox(
              width: itemWidth,
              child: _GridItem(
                label: AppStrings.addCategoryShort,
                isSelected: false,
                onTap: () => _create(context),
                avatar: const SizedBox.square(
                  dimension: _avatarSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTokens.white,
                      border: Border.fromBorderSide(
                        BorderSide(color: AppTokens.dustTaupe),
                      ),
                    ),
                    child: Icon(Icons.add_rounded, color: AppTokens.inkBlack),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GridItem extends StatelessWidget {
  const _GridItem({
    required this.label,
    required this.avatar,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Widget avatar;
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
              child: avatar,
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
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
