/// Repository xác thực: Google, Apple, email, khách và xóa tài khoản.
library;

import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Các phương thức đăng nhập nâng cấp tài khoản khách tại chỗ nếu đang dùng
/// tài khoản khách, nhờ đó dữ liệu đã ghi không bị mất.
abstract interface class AuthRepository {
  Future<void> signInWithGoogle();

  Future<void> signInWithApple();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> createWithEmail({
    required String email,
    required String password,
  });

  Future<void> signInAnonymously();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  /// Tài khoản hiện tại đăng nhập bằng mật khẩu nên cần nhập lại khi xóa.
  bool get requiresPasswordToDelete;

  /// Xác thực lại rồi xóa toàn bộ dữ liệu Firestore và tài khoản Auth.
  Future<void> deleteAccount({String? password});
}

/// Mỗi batch tối đa 500 thao tác, chừa khoảng an toàn.
const int _maxBatchOperations = 450;

const List<String> _userCollections = <String>[
  FirestorePaths.transactions,
  FirestorePaths.wallets,
  FirestorePaths.categories,
  FirestorePaths.budgets,
  FirestorePaths.monthSummaries,
  FirestorePaths.goals,
  FirestorePaths.recurring,
  FirestorePaths.stats,
];

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    this.serverClientId,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final String? serverClientId;

  Future<void>? _googleInitialization;

  @override
  Future<void> signInWithGoogle() async =>
      _signInOrLink(await _googleCredential());

  @override
  Future<void> signInWithApple() async =>
      _signInOrLink(await _appleCredential());

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) => _auth.signInWithEmailAndPassword(email: email, password: password);

  @override
  Future<void> createWithEmail({
    required String email,
    required String password,
  }) async {
    final guest = _guestUser;
    if (guest == null) {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return;
    }
    await guest.linkWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  @override
  Future<void> signInAnonymously() => _auth.signInAnonymously();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() async {
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (error) {
      // Tài khoản email/khách không có phiên Google; không được để lỗi này
      // chặn việc đăng xuất khỏi Firebase.
      developer.log('Bỏ qua đăng xuất Google', error: error);
    }
    await _auth.signOut();
  }

  @override
  bool get requiresPasswordToDelete =>
      _hasProvider(EmailAuthProvider.PROVIDER_ID);

  @override
  Future<void> deleteAccount({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Xác thực lại TRƯỚC khi xóa dữ liệu: Firebase từ chối xóa phiên đăng nhập
    // cũ, nếu xóa dữ liệu trước thì tài khoản sẽ còn lại nhưng trống rỗng.
    await _reauthenticate(user, password);
    await _deleteUserData(user.uid);
    await user.delete();
  }

  User? get _guestUser {
    final user = _auth.currentUser;
    return user != null && user.isAnonymous ? user : null;
  }

  bool _hasProvider(String providerId) =>
      _auth.currentUser?.providerData.any(
        (info) => info.providerId == providerId,
      ) ??
      false;

  Future<void> _signInOrLink(AuthCredential credential) async {
    final guest = _guestUser;
    if (guest == null) {
      await _auth.signInWithCredential(credential);
    } else {
      await guest.linkWithCredential(credential);
    }
  }

  Future<void> _reauthenticate(User user, String? password) async {
    final email = user.email;
    if (requiresPasswordToDelete && email != null) {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password ?? ''),
      );
    } else if (_hasProvider(GoogleAuthProvider.PROVIDER_ID)) {
      await user.reauthenticateWithCredential(await _googleCredential());
    } else if (_hasProvider(AppleAuthProvider.PROVIDER_ID)) {
      await user.reauthenticateWithCredential(await _appleCredential());
    }
  }

  Future<void> _deleteUserData(String uid) async {
    final userRef = _firestore.doc(FirestorePaths.userDoc(uid));
    for (final collection in _userCollections) {
      final query = userRef.collection(collection).limit(_maxBatchOperations);
      var page = await query.get(const GetOptions(source: Source.server));
      while (page.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
        page = await query.get(const GetOptions(source: Source.server));
      }
    }
    await userRef.delete();
  }

  Future<void> _ensureGoogleInitialized() => _googleInitialization ??=
      GoogleSignIn.instance.initialize(serverClientId: serverClientId);

  Future<AuthCredential> _googleCredential() async {
    await _ensureGoogleInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
  }

  Future<AuthCredential> _appleCredential() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: <AppleIDAuthorizationScopes>[
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    return OAuthProvider(AppleAuthProvider.PROVIDER_ID).credential(
      idToken: credential.identityToken,
      accessToken: credential.authorizationCode,
    );
  }
}

/// OAuth Web Client ID, truyền qua `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`
/// để không phải ghi cứng trong mã nguồn.
final googleServerClientIdProvider = Provider<String?>((ref) {
  const clientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  return clientId.isNotEmpty ? clientId : null;
}, name: 'googleServerClientIdProvider');

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    auth: ref.watch(firebaseAuthProvider) ?? FirebaseAuth.instance,
    firestore: ref.watch(firestoreProvider),
    serverClientId: ref.watch(googleServerClientIdProvider),
  ),
  name: 'authRepositoryProvider',
);
