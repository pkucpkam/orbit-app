import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/providers/offline_provider.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';

/// Dải nhỏ báo đang offline; tự ẩn khi có mạng.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOffline = ref.watch(isOfflineProvider).value ?? false;
    if (!isOffline) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space8,
      ),
      decoration: BoxDecoration(
        color: AppTokens.dustTaupe.withValues(alpha: 0.35),
        border: Border(
          bottom: BorderSide(
            color: AppTokens.dustTaupe.withValues(alpha: 0.6),
            width: 0.5,
          ),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.cloud_off_rounded, size: 15.0, color: AppTokens.slateGray),
          SizedBox(width: AppTokens.space8),
          Flexible(
            child: Text(
              AppStrings.offlineBanner,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: AppTokens.weightMedium,
                color: AppTokens.slateGray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
