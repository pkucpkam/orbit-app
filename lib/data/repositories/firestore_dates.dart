import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore lưu [Timestamp] còn `fromJson` cần chuỗi ISO-8601.
Map<String, dynamic> timestampsToIso(
  Map<String, dynamic> data,
  List<String> keys,
) => <String, dynamic>{
  ...data,
  for (final key in keys)
    if (data[key] case final Timestamp timestamp)
      key: timestamp.toDate().toIso8601String(),
};
