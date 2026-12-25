import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/error_state_view.dart';
import 'package:quy_dao/core/widgets/skeleton_box.dart';

/// Hiển thị skeleton, lỗi hoặc nội dung tùy trạng thái của các nguồn dữ liệu.
///
/// Nội dung chỉ hiện khi mọi nguồn trong [values] đã có dữ liệu, tránh việc
/// màn hình nháy số 0 hay trạng thái trống trong lúc đang tải.
class AsyncContent extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.values,
    required this.onRetry,
    required this.builder,
    this.skeletonHeights = const <double>[160.0, 72.0, 72.0, 72.0],
  });

  final List<AsyncValue<Object?>> values;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  /// Chiều cao từng khối skeleton, mô phỏng bố cục của nội dung thật.
  final List<double> skeletonHeights;

  @override
  Widget build(BuildContext context) {
    if (values.every((value) => value.hasValue)) return builder(context);
    if (values.any((value) => value.hasError && !value.hasValue)) {
      return ErrorStateView(onRetry: onRetry);
    }
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppTokens.space20),
      children: <Widget>[
        for (final height in skeletonHeights)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space12),
            child: SkeletonBox(height: height),
          ),
      ],
    );
  }
}
