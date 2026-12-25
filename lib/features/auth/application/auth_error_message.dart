import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Thông báo tiếng Việt cho lỗi đăng nhập, `null` khi người dùng tự hủy.
String? authErrorMessage(Object error) => switch (error) {
  GoogleSignInException(code: GoogleSignInExceptionCode.canceled) => null,
  GoogleSignInException() => AppStrings.authGoogleFailed,
  SignInWithAppleAuthorizationException(
    code: AuthorizationErrorCode.canceled,
  ) =>
    null,
  FirebaseAuthException() => _firebaseMessage(error),
  _ => AppStrings.authUnknownError,
};

String _firebaseMessage(FirebaseAuthException error) {
  if ('${error.message}'.contains('CONFIGURATION_NOT_FOUND')) {
    return AppStrings.authConfigNotFound;
  }
  return switch (error.code) {
    'operation-not-allowed' => AppStrings.authOperationNotAllowed,
    'weak-password' => AppStrings.authWeakPassword,
    'email-already-in-use' ||
    'credential-already-in-use' => AppStrings.authEmailInUse,
    'invalid-email' => AppStrings.authInvalidEmail,
    'user-not-found' => AppStrings.authUserNotFound,
    'wrong-password' || 'invalid-credential' => AppStrings.authWrongPassword,
    'network-request-failed' => AppStrings.authNetworkError,
    'too-many-requests' => AppStrings.authTooManyRequests,
    _ => AppStrings.authUnknownError,
  };
}
