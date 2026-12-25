/// Repository hồ sơ người dùng (`users/{uid}`) và khởi tạo tài khoản mới.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/category_repository.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';
import 'package:quy_dao/data/repositories/wallet_repository.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    this.monthStartDay = 1,
    this.reminderTime = defaultReminderTime,
  });

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserProfile(
      uid: doc.id,
      displayName: data['displayName'] as String? ?? '',
      monthStartDay: data['monthStartDay'] as int? ?? 1,
      reminderTime: data['reminderTime'] as String? ?? defaultReminderTime,
    );
  }

  static const String defaultReminderTime = '21:00';

  /// Giá trị `reminderTime` khi người dùng tắt nhắc nhở.
  static const String reminderOff = '';

  final String uid;
  final String displayName;
  final int monthStartDay;

  /// Giờ nhắc "HH:mm" hoặc [reminderOff].
  final String reminderTime;

  bool get isReminderEnabled => reminderTime != reminderOff;
}

abstract interface class UserRepository {
  /// Hồ sơ người dùng; `null` nghĩa là máy chủ xác nhận chưa có hồ sơ.
  Stream<UserProfile?> watchProfile(String uid);

  Future<void> updateDisplayName(String uid, String displayName);

  Future<void> updateReminderTime(String uid, String reminderTime);

  /// Tạo hồ sơ, bộ danh mục mặc định và ví đầu tiên trong một batch để không
  /// bao giờ tồn tại tài khoản khởi tạo dở dang.
  Future<void> initializeNewUser(
    String uid, {
    required String displayName,
    required Wallet firstWallet,
    required int monthStartDay,
  });

  /// `true` khi dữ liệu đang hiển thị lấy từ cache vì mất kết nối.
  Stream<bool> watchIsFromCache(String uid);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._firestore);

  static const int _schemaVersion = 1;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.doc(FirestorePaths.userDoc(uid));

  @override
  Stream<UserProfile?> watchProfile(String uid) => _user(uid)
      .snapshots(includeMetadataChanges: true)
      // Cache trống không có nghĩa là tài khoản mới: phải đợi máy chủ trả lời,
      // nếu không người dùng cũ trên máy mới sẽ bị đưa vào bước tạo ví.
      .where((doc) => doc.exists || !doc.metadata.isFromCache)
      .map((doc) => doc.exists ? UserProfile.fromDoc(doc) : null);

  @override
  Stream<bool> watchIsFromCache(String uid) => _user(uid)
      .snapshots(includeMetadataChanges: true)
      .map((doc) => doc.metadata.isFromCache)
      .distinct();

  @override
  Future<void> updateDisplayName(String uid, String displayName) =>
      _update(uid, 'displayName', displayName);

  @override
  Future<void> updateReminderTime(String uid, String reminderTime) =>
      _update(uid, 'reminderTime', reminderTime);

  Future<void> _update(String uid, String field, Object value) =>
      commitOfflineFirst(_user(uid).update(<String, dynamic>{field: value}));

  @override
  Future<void> initializeNewUser(
    String uid, {
    required String displayName,
    required Wallet firstWallet,
    required int monthStartDay,
  }) {
    final batch = _firestore.batch()
      ..set(_user(uid), <String, dynamic>{
        'displayName': displayName,
        'currency': 'VND',
        'monthStartDay': monthStartDay,
        'reminderTime': UserProfile.defaultReminderTime,
        'schemaVersion': _schemaVersion,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(
        _firestore.collection(FirestorePaths.walletsCollection(uid)).doc(),
        newWalletToFirestore(firstWallet),
      );
    for (final Category category in defaultCategories) {
      batch.set(
        _firestore.doc(FirestorePaths.categoryDoc(uid, category.id)),
        categoryToFirestore(category),
      );
    }
    return commitOfflineFirst(batch.commit());
  }
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => FirestoreUserRepository(ref.watch(firestoreProvider)),
  name: 'userRepositoryProvider',
);

final userProfileStreamProvider = StreamProvider.autoDispose<UserProfile?>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchProfile(uid);
}, name: 'userProfileStreamProvider');
