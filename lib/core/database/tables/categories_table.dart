import 'package:drift/drift.dart';

/// Curated vocabulary categories (e.g., Everyday English, Communication).
@TableIndex(name: 'idx_categories_sort', columns: {#sortOrder})
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
