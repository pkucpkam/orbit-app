import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';
import 'package:quy_dao/features/recurring/domain/recurring_schedule.dart';

/// Tự ghi các giao dịch định kỳ đến hạn khi mở app (TXN-5).
class RecurringPoster {
  RecurringPoster(this._repository);

  final RecurringRepository _repository;
  Future<int> _queue = Future<int>.value(0);

  /// Trả về số giao dịch đã ghi. Các lần gọi được xếp hàng để hai lượt chạy
  /// chồng nhau không cùng đọc một kỳ chưa ghi.
  Future<int> run(
    String uid, {
    required DateTime today,
    required int monthStartDay,
  }) => _queue = _queue
      .catchError((Object _) => 0)
      .then((_) => _postDue(uid, today, monthStartDay));

  Future<int> _postDue(String uid, DateTime today, int monthStartDay) async {
    var posted = 0;
    for (final recurring in await _repository.watchAll(uid).first) {
      for (final occurrence in dueOccurrences(recurring, today)) {
        await _repository.postOccurrence(
          uid,
          transaction: transactionForOccurrence(
            recurring,
            occurrence,
            monthStartDay: monthStartDay,
            createdAt: DateTime.now(),
          ),
          nextDate: nextOccurrence(recurring, occurrence),
        );
        posted++;
      }
    }
    return posted;
  }
}

final recurringPosterProvider = Provider<RecurringPoster>(
  (ref) => RecurringPoster(ref.watch(recurringRepositoryProvider)),
  name: 'recurringPosterProvider',
);

/// Chạy lại mỗi khi đổi tài khoản, sang ngày mới, hoặc bị `invalidate` sau khi
/// người dùng lưu một mẫu định kỳ.
final recurringPostingProvider = FutureProvider<int>((ref) async {
  final uid = ref.watch(currentUidProvider);
  final monthStartDay = ref.watch(
    userProfileStreamProvider.select((profile) => profile.value?.monthStartDay),
  );
  if (uid == null || monthStartDay == null) return 0;
  return ref
      .watch(recurringPosterProvider)
      .run(uid, today: ref.watch(todayProvider), monthStartDay: monthStartDay);
}, name: 'recurringPostingProvider');
