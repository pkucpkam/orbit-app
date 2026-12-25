import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/biometric_service.dart';
import 'package:quy_dao/core/services/screen_privacy_service.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/features/auth/application/app_lock.dart';

/// Che toàn bộ app cho đến khi xác thực, lúc mở app và khi quay lại sau hơn
/// một phút ở nền.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  static const Duration lockAfter = Duration(minutes: 1);

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _lifecycle;
  late bool _isLocked = ref.read(appLockProvider);
  bool _isAuthenticating = false;
  DateTime? _hiddenAt;

  /// iOS chụp ảnh thu nhỏ ngay sau khi app mất tiêu điểm, nên phải phủ lớp che
  /// từ lúc đó. Android đã có [ScreenPrivacyService] lo.
  bool _isCovered = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: _onHide,
      onShow: _onShow,
      onInactive: () => _setCovered(true),
      onResume: () => _setCovered(false),
    );
    ref.listenManual(
      appLockProvider,
      (_, isEnabled) =>
          ref.read(screenPrivacyServiceProvider).setContentHidden(isEnabled),
      fireImmediately: true,
    );
    if (_isLocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _setCovered(bool isInactive) {
    final isCovered =
        isInactive &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        ref.read(appLockProvider);
    if (isCovered != _isCovered) setState(() => _isCovered = isCovered);
  }

  void _onHide() => _hiddenAt ??= DateTime.now();

  void _onShow() {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null || _isLocked || !ref.read(appLockProvider)) return;
    if (DateTime.now().difference(hiddenAt) < AppLockGate.lockAfter) return;
    setState(() => _isLocked = true);
    unawaited(_unlock());
  }

  Future<void> _unlock() async {
    if (_isAuthenticating) return;
    _isAuthenticating = true;
    final isUnlocked = await ref.read(biometricServiceProvider).authenticate();
    _isAuthenticating = false;
    if (mounted && isUnlocked) setState(() => _isLocked = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Giữ nguyên cây widget để không mất trạng thái màn hình đang mở.
        ExcludeSemantics(
          excluding: _isLocked,
          child: ExcludeFocus(excluding: _isLocked, child: widget.child),
        ),
        if (_isLocked)
          Positioned.fill(child: _LockScreen(onUnlock: _unlock))
        else if (_isCovered)
          const Positioned.fill(
            child: ColoredBox(color: AppTokens.canvasCream),
          ),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.canvasCream,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const OrbitProgressRing(
                progress: 0.75,
                child: Icon(Icons.lock_outline_rounded, size: 32.0),
              ),
              const SizedBox(height: AppTokens.space24),
              const Text(
                AppStrings.appLockedTitle,
                style: AppTextStyles.sheetTitle,
              ),
              const SizedBox(height: AppTokens.space24),
              PillButton(
                label: AppStrings.unlock,
                icon: Icons.fingerprint_rounded,
                onPressed: onUnlock,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
