/// Repository quản lý danh mục thu/chi.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';

abstract interface class CategoryRepository {
  /// Mọi danh mục kể cả đã ẩn, sắp xếp theo `order`.
  Stream<List<Category>> watchAllCategories(String uid);

  /// Tạo mới (id rỗng) hoặc cập nhật danh mục. Danh mục chỉ được ẩn bằng
  /// `archived`, không xóa cứng, để giao dịch cũ vẫn hiển thị đúng. Trả về id.
  Future<String> saveCategory(String uid, Category category);

  /// Lưu thứ tự mới theo vị trí trong [categories].
  Future<void> reorderCategories(String uid, List<Category> categories);
}

/// Bộ danh mục tạo sẵn cho tài khoản mới (CAT-1).
const List<Category> defaultCategories = <Category>[
  // Chi tiêu
  Category(
    id: 'cat_food',
    name: 'Ăn uống',
    type: 'expense',
    icon: '🍜',
    colorToken: 'orange',
    order: 0,
  ),
  Category(
    id: 'cat_transport',
    name: 'Di chuyển',
    type: 'expense',
    icon: '🚗',
    colorToken: 'blue',
    order: 1,
  ),
  Category(
    id: 'cat_shopping',
    name: 'Mua sắm',
    type: 'expense',
    icon: '🛍️',
    colorToken: 'pink',
    order: 2,
  ),
  Category(
    id: 'cat_entertainment',
    name: 'Giải trí',
    type: 'expense',
    icon: '🎮',
    colorToken: 'purple',
    order: 3,
  ),
  Category(
    id: 'cat_health',
    name: 'Sức khỏe',
    type: 'expense',
    icon: '💊',
    colorToken: 'green',
    order: 4,
  ),
  Category(
    id: 'cat_education',
    name: 'Học tập',
    type: 'expense',
    icon: '📚',
    colorToken: 'teal',
    order: 5,
  ),
  Category(
    id: 'cat_bills',
    name: 'Hóa đơn',
    type: 'expense',
    icon: '💡',
    colorToken: 'yellow',
    order: 6,
  ),
  Category(
    id: 'cat_other_expense',
    name: 'Khác',
    type: 'expense',
    icon: '💸',
    colorToken: 'gray',
    order: 7,
  ),
  // Thu nhập
  Category(
    id: 'cat_salary',
    name: 'Lương',
    type: 'income',
    icon: '💰',
    colorToken: 'green',
    order: 0,
  ),
  Category(
    id: 'cat_bonus',
    name: 'Thưởng',
    type: 'income',
    icon: '🎁',
    colorToken: 'orange',
    order: 1,
  ),
  Category(
    id: 'cat_freelance',
    name: 'Freelance',
    type: 'income',
    icon: '💻',
    colorToken: 'blue',
    order: 2,
  ),
  Category(
    id: 'cat_other_income',
    name: 'Thu nhập khác',
    type: 'income',
    icon: '💵',
    colorToken: 'teal',
    order: 3,
  ),
];

Map<String, dynamic> categoryToFirestore(Category category) =>
    category.toJson()..remove('id');

class FirestoreCategoryRepository implements CategoryRepository {
  FirestoreCategoryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _categories(String uid) =>
      _firestore.collection(FirestorePaths.categoriesCollection(uid));

  @override
  Stream<List<Category>> watchAllCategories(String uid) =>
      _categories(uid).snapshots().map(
        (snapshot) =>
            snapshot.docs
                .map(
                  (doc) => Category.fromJson(<String, dynamic>{
                    ...doc.data(),
                    'id': doc.id,
                  }),
                )
                .toList()
              ..sort((a, b) => a.order.compareTo(b.order)),
      );

  @override
  Future<String> saveCategory(String uid, Category category) async {
    final ref = _categories(uid).doc(category.id.isEmpty ? null : category.id);
    await commitOfflineFirst(ref.set(categoryToFirestore(category)));
    return ref.id;
  }

  @override
  Future<void> reorderCategories(String uid, List<Category> categories) {
    final batch = _firestore.batch();
    for (final (index, category) in categories.indexed) {
      batch.update(_categories(uid).doc(category.id), <String, dynamic>{
        'order': index,
      });
    }
    return commitOfflineFirst(batch.commit());
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => FirestoreCategoryRepository(ref.watch(firestoreProvider)),
  name: 'categoryRepositoryProvider',
);

final allCategoriesStreamProvider = StreamProvider.autoDispose<List<Category>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <Category>[]);
  return ref.watch(categoryRepositoryProvider).watchAllCategories(uid);
}, name: 'allCategoriesStreamProvider');
