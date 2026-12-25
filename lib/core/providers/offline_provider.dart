import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

/// Firestore luôn trả dữ liệu cache trước rồi mới tới máy chủ, nên chỉ coi là
/// offline khi trạng thái cache kéo dài quá khoảng này.
const Duration _offlineGracePeriod = Duration(seconds: 4);

/// `true` khi app đang chạy bằng dữ liệu cục bộ vì mất kết nối.
final isOfflineProvider = StreamProvider<bool>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(false);

  final controller = StreamController<bool>()..add(false);
  Timer? graceTimer;
  final subscription = ref
      .watch(userRepositoryProvider)
      .watchIsFromCache(uid)
      .listen((isFromCache) {
        graceTimer?.cancel();
        if (isFromCache) {
          graceTimer = Timer(_offlineGracePeriod, () => controller.add(true));
        } else {
          controller.add(false);
        }
      }, onError: (Object _) => controller.add(false));

  ref.onDispose(() {
    graceTimer?.cancel();
    unawaited(subscription.cancel());
    unawaited(controller.close());
  });
  return controller.stream.distinct();
}, name: 'isOfflineProvider');
