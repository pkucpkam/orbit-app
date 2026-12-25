import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/category_repository.dart';

/// Quản lý danh mục: thêm, sửa, ẩn và kéo thả để sắp xếp (CAT-1).
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  String _type = TransactionType.expense;

  Future<void> _reorder(List<Category> active, int from, int to) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final reordered = List<Category>.of(active);
    reordered.insert(to, reordered.removeAt(from));
    try {
      await ref
          .read(categoryRepositoryProvider)
          .reorderCategories(uid, reordered);
    } catch (_) {
      showNoticeOn(messenger, AppStrings.errorGeneral);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(allCategoriesStreamProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.categories),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.addCategory,
            onPressed: () =>
                showAppSheet<void>(context, CategorySheet(type: _type)),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppTokens.space20),
            child: SegmentedPills<String>(
              options: const <String, String>{
                TransactionType.expense: AppStrings.expense,
                TransactionType.income: AppStrings.income,
              },
              selected: _type,
              onChanged: (type) => setState(() => _type = type),
            ),
          ),
          Expanded(
            child: AsyncContent(
              values: <AsyncValue<Object?>>[categories],
              onRetry: () => ref.invalidate(allCategoriesStreamProvider),
              builder: (_) => _buildList(
                categories.requireValue
                    .where((category) => category.type == _type)
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Category> categories) {
    final active = categories.where((c) => !c.archived).toList();
    final hidden = categories.where((c) => c.archived).toList();
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
          sliver: SliverReorderableList(
            itemCount: active.length,
            // Khi kéo xuống, Flutter tính vị trí đích trước lúc gỡ phần tử ra.
            onReorder: (from, to) =>
                _reorder(active, from, to > from ? to - 1 : to),
            itemBuilder: (context, index) => _CategoryRow(
              key: ValueKey<String>(active[index].id),
              category: active[index],
              dragIndex: index,
            ),
          ),
        ),
        if (hidden.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
            sliver: SliverList.list(
              children: <Widget>[
                const SectionHeader(title: AppStrings.hidden),
                for (final category in hidden) _CategoryRow(category: category),
              ],
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppTokens.space32)),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({super.key, required this.category, this.dragIndex});

  final Category category;

  /// Vị trí trong danh sách kéo thả; `null` thì không kéo được.
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space8,
        ),
        onTap: () => showAppSheet<void>(
          context,
          CategorySheet(type: category.type, category: category),
        ),
        child: Row(
          children: <Widget>[
            CategoryAvatar(
              iconName: category.icon,
              colorToken: category.colorToken,
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Text(category.name, style: AppTextStyles.itemTitle),
            ),
            if (dragIndex != null)
              ReorderableDragStartListener(
                index: dragIndex!,
                child: const SizedBox.square(
                  dimension: 48.0,
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: AppTokens.slateGray,
                    semanticLabel: AppStrings.reorder,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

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
