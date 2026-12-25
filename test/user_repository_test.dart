import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

void main() {
  const uid = 'new_user_456';
  late FakeFirebaseFirestore firestore;
  late FirestoreUserRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreUserRepository(firestore);
  });

  Future<void> initialize() => repository.initializeNewUser(
    uid,
    displayName: 'Trần Văn A',
    firstWallet: const Wallet(
      id: '',
      name: 'Tiền mặt',
      type: 'cash',
      balance: 500000,
      initialBalance: 500000,
    ),
    monthStartDay: 25,
  );

  test('watchProfile trả về null khi tài khoản chưa có hồ sơ', () async {
    expect(await repository.watchProfile(uid).first, isNull);
  });

  test('initializeNewUser tạo hồ sơ, 12 danh mục và ví đầu tiên', () async {
    await initialize();

    final profile = await repository.watchProfile(uid).first;
    expect(profile?.displayName, 'Trần Văn A');
    expect(profile?.monthStartDay, 25);
    expect(profile?.reminderTime, UserProfile.defaultReminderTime);

    final categories = await firestore
        .collection(FirestorePaths.categoriesCollection(uid))
        .get();
    expect(categories.docs, hasLength(12));

    final wallets = await firestore
        .collection(FirestorePaths.walletsCollection(uid))
        .get();
    expect(wallets.docs.single.data()['name'], 'Tiền mặt');
    expect(wallets.docs.single.data()['balance'], 500000);
  });

  test('Tắt nhắc nhở lưu chuỗi rỗng', () async {
    await initialize();
    await repository.updateReminderTime(uid, UserProfile.reminderOff);
    final profile = await repository.watchProfile(uid).first;
    expect(profile?.isReminderEnabled, isFalse);
  });
}
