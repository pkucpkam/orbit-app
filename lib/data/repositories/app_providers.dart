/// Provider gốc cho các dịch vụ Firebase, tách riêng để dễ thay thế khi test.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `null` khi Firebase chưa được khởi tạo.
final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  try {
    return FirebaseAuth.instance;
  } catch (_) {
    return null;
  }
}, name: 'firebaseAuthProvider');

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
  name: 'firestoreProvider',
);

/// Người dùng hiện tại, `null` khi chưa đăng nhập.
///
/// Dùng `userChanges` thay cho `authStateChanges` để nhận được cả lúc tài khoản
/// khách được nâng cấp thành tài khoản thật (uid không đổi).
final currentUserProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth == null ? Stream.value(null) : auth.userChanges();
}, name: 'currentUserProvider');

final currentUidProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider).value?.uid,
  name: 'currentUidProvider',
);
