import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

abstract interface class FileShareService {
  /// Mở bảng chia sẻ của hệ điều hành với một file CSV.
  Future<void> shareCsv({required String fileName, required String content});
}

class SystemFileShareService implements FileShareService {
  const SystemFileShareService();

  @override
  Future<void> shareCsv({
    required String fileName,
    required String content,
  }) async {
    final file = XFile.fromData(utf8.encode(content), mimeType: 'text/csv');
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[file], fileNameOverrides: <String>[fileName]),
    );
  }
}

final fileShareServiceProvider = Provider<FileShareService>(
  (ref) => const SystemFileShareService(),
  name: 'fileShareServiceProvider',
);
