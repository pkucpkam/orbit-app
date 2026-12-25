import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/error_state_view.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';
import 'package:quy_dao/features/auth/application/session.dart';

/// Màn chờ trong lúc khôi phục phiên đăng nhập và tải hồ sơ.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasError = ref.watch(sessionProvider) == SessionStatus.error;
    return Scaffold(
      body: SafeArea(
        child: hasError
            ? ErrorStateView(
                onRetry: () => ref.invalidate(userProfileStreamProvider),
              )
            : const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    OrbitProgressRing(progress: 0.75, size: 88.0),
                    SizedBox(height: AppTokens.space24),
                    Text(AppStrings.appName, style: AppTextStyles.screenTitle),
                  ],
                ),
              ),
      ),
    );
  }
}
