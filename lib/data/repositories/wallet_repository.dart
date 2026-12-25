/// Repository quản lý ví.
///
/// `balance` chỉ thay đổi bằng [FieldValue.increment], không bao giờ ghi đè.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';

abstract interface class WalletRepository {
  /// Mọi ví, kể cả ví đã ẩn, sắp xếp theo `order`.
  Stream<List<Wallet>> watchAllWallets(String uid);

  /// Tạo ví với số dư bằng số dư ban đầu.
  Future<void> createWallet(String uid, Wallet wallet);

  /// Cập nhật tên, loại, trạng thái ẩn. Đổi số dư ban đầu sẽ cộng đúng phần
  /// chênh lệch vào số dư hiện tại.
  Future<void> updateWallet(String uid, Wallet oldWallet, Wallet newWallet);
}

Map<String, dynamic> newWalletToFirestore(Wallet wallet) => <String, dynamic>{
  'name': wallet.name,
  'type': wallet.type,
  'balance': wallet.initialBalance,
  'initialBalance': wallet.initialBalance,
  'archived': false,
  'order': wallet.order,
};

class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _wallets(String uid) =>
      _firestore.collection(FirestorePaths.walletsCollection(uid));

  @override
  Stream<List<Wallet>> watchAllWallets(String uid) =>
      _wallets(uid).snapshots().map(
        (snapshot) =>
            snapshot.docs
                .map(
                  (doc) => Wallet.fromJson(<String, dynamic>{
                    ...doc.data(),
                    'id': doc.id,
                  }),
                )
                .toList()
              ..sort((a, b) => a.order.compareTo(b.order)),
      );

  @override
  Future<void> createWallet(String uid, Wallet wallet) =>
      commitOfflineFirst(_wallets(uid).doc().set(newWalletToFirestore(wallet)));

  @override
  Future<void> updateWallet(String uid, Wallet oldWallet, Wallet newWallet) {
    final adjustment = newWallet.initialBalance - oldWallet.initialBalance;
    return commitOfflineFirst(
      _wallets(uid).doc(oldWallet.id).update(<String, dynamic>{
        'name': newWallet.name,
        'type': newWallet.type,
        'archived': newWallet.archived,
        if (adjustment != 0) ...<String, dynamic>{
          'initialBalance': newWallet.initialBalance,
          'balance': FieldValue.increment(adjustment),
        },
      }),
    );
  }
}

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => FirestoreWalletRepository(ref.watch(firestoreProvider)),
  name: 'walletRepositoryProvider',
);

final allWalletsStreamProvider = StreamProvider.autoDispose<List<Wallet>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <Wallet>[]);
  return ref.watch(walletRepositoryProvider).watchAllWallets(uid);
}, name: 'allWalletsStreamProvider');
