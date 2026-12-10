import 'package:drift/drift.dart';

mixin Audit on Table {
  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Deterministic Last-Write-Wins (LWW) merging
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft-delete tombstone: null = active, timestamp = deleted
  DateTimeColumn get deletedAt => dateTime().nullable()();
}
