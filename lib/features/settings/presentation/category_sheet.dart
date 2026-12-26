import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/category_repository.dart';

/// Tạo hoặc sửa danh mục; đóng sheet với id của danh mục vừa lưu.
class CategorySheet extends ConsumerStatefulWidget {
  const CategorySheet({super.key, required this.type, this.category});

  final String type;
  final Category? category;

  @override
  ConsumerState<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<CategorySheet>
    with SaveFormState {
  late final Category? _category = widget.category;
  late final TextEditingController _nameController = TextEditingController(
    text: _category?.name,
  );
  late String _icon = _category?.icon ?? AppStrings.categoryEmojis.first;
  late String _colorToken =
      _category?.colorToken ?? AppTokens.categoryColors.keys.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save({bool? isArchived}) {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showFormError(AppStrings.enterCategoryName);
      return;
    }
    submitForm(
      (uid) => ref
          .read(categoryRepositoryProvider)
          .saveCategory(
            uid,
            Category(
              id: _category?.id ?? '',
              name: name,
              type: widget.type,
              icon: _icon,
              colorToken: _colorToken,
              order: _category?.order ?? ref.read(categoryMapProvider).length,
              archived: isArchived ?? _category?.archived ?? false,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = _category;
    return AppSheet(
      title: category == null
          ? AppStrings.addCategory
          : AppStrings.editCategory,
      footer: buildSaveFooter(
        onSave: _save,
        secondaryActions: <String, VoidCallback>{
          if (category != null)
            category.archived ? AppStrings.restore : AppStrings.hide: () =>
                _save(isArchived: !category.archived),
        },
      ),
      children: <Widget>[
        EmojiPicker(
          values: AppStrings.categoryEmojis,
          selected: _icon,
          onChanged: (icon) => setState(() => _icon = icon),
        ),
        const FieldLabel(AppStrings.categoryName),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
        ),
        const FieldLabel(AppStrings.color),
        ColorTokenPicker(
          selected: _colorToken,
          onChanged: (token) => setState(() => _colorToken = token),
        ),
      ],
    );
  }
}
