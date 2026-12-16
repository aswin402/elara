import 'package:drift/drift.dart';

/// Primary vocabulary entries table. Remotely updatable via incremental sync.
@TableIndex(name: 'idx_words_word', columns: {#word})
@TableIndex(name: 'idx_words_category', columns: {#categoryId})
@TableIndex(name: 'idx_words_difficulty', columns: {#difficulty})
@TableIndex(name: 'idx_words_published', columns: {#published})
class Words extends Table {
  TextColumn get id => text()();
  TextColumn get word => text()();
  TextColumn get pronunciation => text()();
  TextColumn get phonetic => text()();
  TextColumn get partOfSpeech => text()();
  TextColumn get definition => text()();
  TextColumn get detailedMeaning => text().withDefault(const Constant(''))();
  TextColumn get usage => text()();
  TextColumn get difficulty => text()();
  TextColumn get categoryId =>
      text().customConstraint('NOT NULL REFERENCES categories(id)')();
  TextColumn get audioUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get published => boolean().withDefault(const Constant(true))();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
