import 'package:drift/drift.dart';

@TableIndex(name: 'idx_synonyms_word', columns: {#wordId})
class Synonyms extends Table {
  TextColumn get id => text()();
  TextColumn get wordId => text()
      .customConstraint('NOT NULL REFERENCES words(id) ON DELETE CASCADE')();
  TextColumn get synonym => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_antonyms_word', columns: {#wordId})
class Antonyms extends Table {
  TextColumn get id => text()();
  TextColumn get wordId => text()
      .customConstraint('NOT NULL REFERENCES words(id) ON DELETE CASCADE')();
  TextColumn get antonym => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_examples_word', columns: {#wordId})
class Examples extends Table {
  TextColumn get id => text()();
  TextColumn get wordId => text()
      .customConstraint('NOT NULL REFERENCES words(id) ON DELETE CASCADE')();
  TextColumn get sentence => text()();
  TextColumn get explanation => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_phrases_word', columns: {#wordId})
class Phrases extends Table {
  TextColumn get id => text()();
  TextColumn get wordId => text()
      .customConstraint('NOT NULL REFERENCES words(id) ON DELETE CASCADE')();
  TextColumn get phrase => text()();
  TextColumn get meaning => text().withDefault(const Constant(''))();
  TextColumn get example => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}
