// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vocabulary_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CategoryModel {
  String get id;
  String get name;
  String get description;
  int get sortOrder;
  int get wordCount;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CategoryModelCopyWith<CategoryModel> get copyWith =>
      _$CategoryModelCopyWithImpl<CategoryModel>(
          this as CategoryModel, _$identity);

  /// Serializes this CategoryModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CategoryModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.wordCount, wordCount) ||
                other.wordCount == wordCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, description, sortOrder, wordCount);

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, description: $description, sortOrder: $sortOrder, wordCount: $wordCount)';
  }
}

/// @nodoc
abstract mixin class $CategoryModelCopyWith<$Res> {
  factory $CategoryModelCopyWith(
          CategoryModel value, $Res Function(CategoryModel) _then) =
      _$CategoryModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      int sortOrder,
      int wordCount});
}

/// @nodoc
class _$CategoryModelCopyWithImpl<$Res>
    implements $CategoryModelCopyWith<$Res> {
  _$CategoryModelCopyWithImpl(this._self, this._then);

  final CategoryModel _self;
  final $Res Function(CategoryModel) _then;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? sortOrder = null,
    Object? wordCount = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      sortOrder: null == sortOrder
          ? _self.sortOrder
          : sortOrder // ignore: cast_nullable_to_non_nullable
              as int,
      wordCount: null == wordCount
          ? _self.wordCount
          : wordCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [CategoryModel].
extension CategoryModelPatterns on CategoryModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_CategoryModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CategoryModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_CategoryModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CategoryModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_CategoryModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CategoryModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String name, String description, int sortOrder,
            int wordCount)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CategoryModel() when $default != null:
        return $default(_that.id, _that.name, _that.description,
            _that.sortOrder, _that.wordCount);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String name, String description, int sortOrder,
            int wordCount)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CategoryModel():
        return $default(_that.id, _that.name, _that.description,
            _that.sortOrder, _that.wordCount);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String name, String description, int sortOrder,
            int wordCount)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CategoryModel() when $default != null:
        return $default(_that.id, _that.name, _that.description,
            _that.sortOrder, _that.wordCount);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CategoryModel implements CategoryModel {
  const _CategoryModel(
      {required this.id,
      required this.name,
      required this.description,
      this.sortOrder = 0,
      this.wordCount = 0});
  factory _CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  @JsonKey()
  final int sortOrder;
  @override
  @JsonKey()
  final int wordCount;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CategoryModelCopyWith<_CategoryModel> get copyWith =>
      __$CategoryModelCopyWithImpl<_CategoryModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CategoryModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CategoryModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.wordCount, wordCount) ||
                other.wordCount == wordCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, description, sortOrder, wordCount);

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, description: $description, sortOrder: $sortOrder, wordCount: $wordCount)';
  }
}

/// @nodoc
abstract mixin class _$CategoryModelCopyWith<$Res>
    implements $CategoryModelCopyWith<$Res> {
  factory _$CategoryModelCopyWith(
          _CategoryModel value, $Res Function(_CategoryModel) _then) =
      __$CategoryModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      int sortOrder,
      int wordCount});
}

/// @nodoc
class __$CategoryModelCopyWithImpl<$Res>
    implements _$CategoryModelCopyWith<$Res> {
  __$CategoryModelCopyWithImpl(this._self, this._then);

  final _CategoryModel _self;
  final $Res Function(_CategoryModel) _then;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? sortOrder = null,
    Object? wordCount = null,
  }) {
    return _then(_CategoryModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      sortOrder: null == sortOrder
          ? _self.sortOrder
          : sortOrder // ignore: cast_nullable_to_non_nullable
              as int,
      wordCount: null == wordCount
          ? _self.wordCount
          : wordCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$WordExampleModel {
  String get id;
  String get sentence;
  String get explanation;

  /// Create a copy of WordExampleModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WordExampleModelCopyWith<WordExampleModel> get copyWith =>
      _$WordExampleModelCopyWithImpl<WordExampleModel>(
          this as WordExampleModel, _$identity);

  /// Serializes this WordExampleModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WordExampleModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sentence, sentence) ||
                other.sentence == sentence) &&
            (identical(other.explanation, explanation) ||
                other.explanation == explanation));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, sentence, explanation);

  @override
  String toString() {
    return 'WordExampleModel(id: $id, sentence: $sentence, explanation: $explanation)';
  }
}

/// @nodoc
abstract mixin class $WordExampleModelCopyWith<$Res> {
  factory $WordExampleModelCopyWith(
          WordExampleModel value, $Res Function(WordExampleModel) _then) =
      _$WordExampleModelCopyWithImpl;
  @useResult
  $Res call({String id, String sentence, String explanation});
}

/// @nodoc
class _$WordExampleModelCopyWithImpl<$Res>
    implements $WordExampleModelCopyWith<$Res> {
  _$WordExampleModelCopyWithImpl(this._self, this._then);

  final WordExampleModel _self;
  final $Res Function(WordExampleModel) _then;

  /// Create a copy of WordExampleModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sentence = null,
    Object? explanation = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      sentence: null == sentence
          ? _self.sentence
          : sentence // ignore: cast_nullable_to_non_nullable
              as String,
      explanation: null == explanation
          ? _self.explanation
          : explanation // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [WordExampleModel].
extension WordExampleModelPatterns on WordExampleModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_WordExampleModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordExampleModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_WordExampleModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordExampleModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_WordExampleModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordExampleModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String sentence, String explanation)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordExampleModel() when $default != null:
        return $default(_that.id, _that.sentence, _that.explanation);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String sentence, String explanation) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordExampleModel():
        return $default(_that.id, _that.sentence, _that.explanation);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String sentence, String explanation)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordExampleModel() when $default != null:
        return $default(_that.id, _that.sentence, _that.explanation);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _WordExampleModel implements WordExampleModel {
  const _WordExampleModel(
      {required this.id, required this.sentence, this.explanation = ''});
  factory _WordExampleModel.fromJson(Map<String, dynamic> json) =>
      _$WordExampleModelFromJson(json);

  @override
  final String id;
  @override
  final String sentence;
  @override
  @JsonKey()
  final String explanation;

  /// Create a copy of WordExampleModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WordExampleModelCopyWith<_WordExampleModel> get copyWith =>
      __$WordExampleModelCopyWithImpl<_WordExampleModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$WordExampleModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WordExampleModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sentence, sentence) ||
                other.sentence == sentence) &&
            (identical(other.explanation, explanation) ||
                other.explanation == explanation));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, sentence, explanation);

  @override
  String toString() {
    return 'WordExampleModel(id: $id, sentence: $sentence, explanation: $explanation)';
  }
}

/// @nodoc
abstract mixin class _$WordExampleModelCopyWith<$Res>
    implements $WordExampleModelCopyWith<$Res> {
  factory _$WordExampleModelCopyWith(
          _WordExampleModel value, $Res Function(_WordExampleModel) _then) =
      __$WordExampleModelCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String sentence, String explanation});
}

/// @nodoc
class __$WordExampleModelCopyWithImpl<$Res>
    implements _$WordExampleModelCopyWith<$Res> {
  __$WordExampleModelCopyWithImpl(this._self, this._then);

  final _WordExampleModel _self;
  final $Res Function(_WordExampleModel) _then;

  /// Create a copy of WordExampleModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? sentence = null,
    Object? explanation = null,
  }) {
    return _then(_WordExampleModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      sentence: null == sentence
          ? _self.sentence
          : sentence // ignore: cast_nullable_to_non_nullable
              as String,
      explanation: null == explanation
          ? _self.explanation
          : explanation // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$WordPhraseModel {
  String get id;
  String get phrase;
  String get meaning;
  String get example;

  /// Create a copy of WordPhraseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WordPhraseModelCopyWith<WordPhraseModel> get copyWith =>
      _$WordPhraseModelCopyWithImpl<WordPhraseModel>(
          this as WordPhraseModel, _$identity);

  /// Serializes this WordPhraseModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WordPhraseModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.phrase, phrase) || other.phrase == phrase) &&
            (identical(other.meaning, meaning) || other.meaning == meaning) &&
            (identical(other.example, example) || other.example == example));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, phrase, meaning, example);

  @override
  String toString() {
    return 'WordPhraseModel(id: $id, phrase: $phrase, meaning: $meaning, example: $example)';
  }
}

/// @nodoc
abstract mixin class $WordPhraseModelCopyWith<$Res> {
  factory $WordPhraseModelCopyWith(
          WordPhraseModel value, $Res Function(WordPhraseModel) _then) =
      _$WordPhraseModelCopyWithImpl;
  @useResult
  $Res call({String id, String phrase, String meaning, String example});
}

/// @nodoc
class _$WordPhraseModelCopyWithImpl<$Res>
    implements $WordPhraseModelCopyWith<$Res> {
  _$WordPhraseModelCopyWithImpl(this._self, this._then);

  final WordPhraseModel _self;
  final $Res Function(WordPhraseModel) _then;

  /// Create a copy of WordPhraseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? phrase = null,
    Object? meaning = null,
    Object? example = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      phrase: null == phrase
          ? _self.phrase
          : phrase // ignore: cast_nullable_to_non_nullable
              as String,
      meaning: null == meaning
          ? _self.meaning
          : meaning // ignore: cast_nullable_to_non_nullable
              as String,
      example: null == example
          ? _self.example
          : example // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [WordPhraseModel].
extension WordPhraseModelPatterns on WordPhraseModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_WordPhraseModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordPhraseModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_WordPhraseModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordPhraseModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_WordPhraseModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordPhraseModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String phrase, String meaning, String example)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordPhraseModel() when $default != null:
        return $default(_that.id, _that.phrase, _that.meaning, _that.example);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String phrase, String meaning, String example)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordPhraseModel():
        return $default(_that.id, _that.phrase, _that.meaning, _that.example);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String phrase, String meaning, String example)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordPhraseModel() when $default != null:
        return $default(_that.id, _that.phrase, _that.meaning, _that.example);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _WordPhraseModel implements WordPhraseModel {
  const _WordPhraseModel(
      {required this.id,
      required this.phrase,
      this.meaning = '',
      this.example = ''});
  factory _WordPhraseModel.fromJson(Map<String, dynamic> json) =>
      _$WordPhraseModelFromJson(json);

  @override
  final String id;
  @override
  final String phrase;
  @override
  @JsonKey()
  final String meaning;
  @override
  @JsonKey()
  final String example;

  /// Create a copy of WordPhraseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WordPhraseModelCopyWith<_WordPhraseModel> get copyWith =>
      __$WordPhraseModelCopyWithImpl<_WordPhraseModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$WordPhraseModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WordPhraseModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.phrase, phrase) || other.phrase == phrase) &&
            (identical(other.meaning, meaning) || other.meaning == meaning) &&
            (identical(other.example, example) || other.example == example));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, phrase, meaning, example);

  @override
  String toString() {
    return 'WordPhraseModel(id: $id, phrase: $phrase, meaning: $meaning, example: $example)';
  }
}

/// @nodoc
abstract mixin class _$WordPhraseModelCopyWith<$Res>
    implements $WordPhraseModelCopyWith<$Res> {
  factory _$WordPhraseModelCopyWith(
          _WordPhraseModel value, $Res Function(_WordPhraseModel) _then) =
      __$WordPhraseModelCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String phrase, String meaning, String example});
}

/// @nodoc
class __$WordPhraseModelCopyWithImpl<$Res>
    implements _$WordPhraseModelCopyWith<$Res> {
  __$WordPhraseModelCopyWithImpl(this._self, this._then);

  final _WordPhraseModel _self;
  final $Res Function(_WordPhraseModel) _then;

  /// Create a copy of WordPhraseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? phrase = null,
    Object? meaning = null,
    Object? example = null,
  }) {
    return _then(_WordPhraseModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      phrase: null == phrase
          ? _self.phrase
          : phrase // ignore: cast_nullable_to_non_nullable
              as String,
      meaning: null == meaning
          ? _self.meaning
          : meaning // ignore: cast_nullable_to_non_nullable
              as String,
      example: null == example
          ? _self.example
          : example // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$WordProgressModel {
  String get wordId;
  LearningStatus get status;
  int get reviewCount;
  int get correctCount;
  int get incorrectCount;
  int get confidence;
  double get easeFactor;
  int get intervalDays;
  DateTime? get learnedAt;
  DateTime? get lastReviewedAt;
  DateTime? get nextReviewAt;

  /// Create a copy of WordProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WordProgressModelCopyWith<WordProgressModel> get copyWith =>
      _$WordProgressModelCopyWithImpl<WordProgressModel>(
          this as WordProgressModel, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WordProgressModel &&
            (identical(other.wordId, wordId) || other.wordId == wordId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            (identical(other.correctCount, correctCount) ||
                other.correctCount == correctCount) &&
            (identical(other.incorrectCount, incorrectCount) ||
                other.incorrectCount == incorrectCount) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.easeFactor, easeFactor) ||
                other.easeFactor == easeFactor) &&
            (identical(other.intervalDays, intervalDays) ||
                other.intervalDays == intervalDays) &&
            (identical(other.learnedAt, learnedAt) ||
                other.learnedAt == learnedAt) &&
            (identical(other.lastReviewedAt, lastReviewedAt) ||
                other.lastReviewedAt == lastReviewedAt) &&
            (identical(other.nextReviewAt, nextReviewAt) ||
                other.nextReviewAt == nextReviewAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      wordId,
      status,
      reviewCount,
      correctCount,
      incorrectCount,
      confidence,
      easeFactor,
      intervalDays,
      learnedAt,
      lastReviewedAt,
      nextReviewAt);

  @override
  String toString() {
    return 'WordProgressModel(wordId: $wordId, status: $status, reviewCount: $reviewCount, correctCount: $correctCount, incorrectCount: $incorrectCount, confidence: $confidence, easeFactor: $easeFactor, intervalDays: $intervalDays, learnedAt: $learnedAt, lastReviewedAt: $lastReviewedAt, nextReviewAt: $nextReviewAt)';
  }
}

/// @nodoc
abstract mixin class $WordProgressModelCopyWith<$Res> {
  factory $WordProgressModelCopyWith(
          WordProgressModel value, $Res Function(WordProgressModel) _then) =
      _$WordProgressModelCopyWithImpl;
  @useResult
  $Res call(
      {String wordId,
      LearningStatus status,
      int reviewCount,
      int correctCount,
      int incorrectCount,
      int confidence,
      double easeFactor,
      int intervalDays,
      DateTime? learnedAt,
      DateTime? lastReviewedAt,
      DateTime? nextReviewAt});
}

/// @nodoc
class _$WordProgressModelCopyWithImpl<$Res>
    implements $WordProgressModelCopyWith<$Res> {
  _$WordProgressModelCopyWithImpl(this._self, this._then);

  final WordProgressModel _self;
  final $Res Function(WordProgressModel) _then;

  /// Create a copy of WordProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? wordId = null,
    Object? status = null,
    Object? reviewCount = null,
    Object? correctCount = null,
    Object? incorrectCount = null,
    Object? confidence = null,
    Object? easeFactor = null,
    Object? intervalDays = null,
    Object? learnedAt = freezed,
    Object? lastReviewedAt = freezed,
    Object? nextReviewAt = freezed,
  }) {
    return _then(_self.copyWith(
      wordId: null == wordId
          ? _self.wordId
          : wordId // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LearningStatus,
      reviewCount: null == reviewCount
          ? _self.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
      correctCount: null == correctCount
          ? _self.correctCount
          : correctCount // ignore: cast_nullable_to_non_nullable
              as int,
      incorrectCount: null == incorrectCount
          ? _self.incorrectCount
          : incorrectCount // ignore: cast_nullable_to_non_nullable
              as int,
      confidence: null == confidence
          ? _self.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as int,
      easeFactor: null == easeFactor
          ? _self.easeFactor
          : easeFactor // ignore: cast_nullable_to_non_nullable
              as double,
      intervalDays: null == intervalDays
          ? _self.intervalDays
          : intervalDays // ignore: cast_nullable_to_non_nullable
              as int,
      learnedAt: freezed == learnedAt
          ? _self.learnedAt
          : learnedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastReviewedAt: freezed == lastReviewedAt
          ? _self.lastReviewedAt
          : lastReviewedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      nextReviewAt: freezed == nextReviewAt
          ? _self.nextReviewAt
          : nextReviewAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// Adds pattern-matching-related methods to [WordProgressModel].
extension WordProgressModelPatterns on WordProgressModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_WordProgressModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordProgressModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_WordProgressModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordProgressModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_WordProgressModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordProgressModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String wordId,
            LearningStatus status,
            int reviewCount,
            int correctCount,
            int incorrectCount,
            int confidence,
            double easeFactor,
            int intervalDays,
            DateTime? learnedAt,
            DateTime? lastReviewedAt,
            DateTime? nextReviewAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordProgressModel() when $default != null:
        return $default(
            _that.wordId,
            _that.status,
            _that.reviewCount,
            _that.correctCount,
            _that.incorrectCount,
            _that.confidence,
            _that.easeFactor,
            _that.intervalDays,
            _that.learnedAt,
            _that.lastReviewedAt,
            _that.nextReviewAt);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String wordId,
            LearningStatus status,
            int reviewCount,
            int correctCount,
            int incorrectCount,
            int confidence,
            double easeFactor,
            int intervalDays,
            DateTime? learnedAt,
            DateTime? lastReviewedAt,
            DateTime? nextReviewAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordProgressModel():
        return $default(
            _that.wordId,
            _that.status,
            _that.reviewCount,
            _that.correctCount,
            _that.incorrectCount,
            _that.confidence,
            _that.easeFactor,
            _that.intervalDays,
            _that.learnedAt,
            _that.lastReviewedAt,
            _that.nextReviewAt);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String wordId,
            LearningStatus status,
            int reviewCount,
            int correctCount,
            int incorrectCount,
            int confidence,
            double easeFactor,
            int intervalDays,
            DateTime? learnedAt,
            DateTime? lastReviewedAt,
            DateTime? nextReviewAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordProgressModel() when $default != null:
        return $default(
            _that.wordId,
            _that.status,
            _that.reviewCount,
            _that.correctCount,
            _that.incorrectCount,
            _that.confidence,
            _that.easeFactor,
            _that.intervalDays,
            _that.learnedAt,
            _that.lastReviewedAt,
            _that.nextReviewAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _WordProgressModel implements WordProgressModel {
  const _WordProgressModel(
      {required this.wordId,
      this.status = LearningStatus.newWord,
      this.reviewCount = 0,
      this.correctCount = 0,
      this.incorrectCount = 0,
      this.confidence = 3,
      this.easeFactor = 2.5,
      this.intervalDays = 0,
      this.learnedAt,
      this.lastReviewedAt,
      this.nextReviewAt});

  @override
  final String wordId;
  @override
  @JsonKey()
  final LearningStatus status;
  @override
  @JsonKey()
  final int reviewCount;
  @override
  @JsonKey()
  final int correctCount;
  @override
  @JsonKey()
  final int incorrectCount;
  @override
  @JsonKey()
  final int confidence;
  @override
  @JsonKey()
  final double easeFactor;
  @override
  @JsonKey()
  final int intervalDays;
  @override
  final DateTime? learnedAt;
  @override
  final DateTime? lastReviewedAt;
  @override
  final DateTime? nextReviewAt;

  /// Create a copy of WordProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WordProgressModelCopyWith<_WordProgressModel> get copyWith =>
      __$WordProgressModelCopyWithImpl<_WordProgressModel>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WordProgressModel &&
            (identical(other.wordId, wordId) || other.wordId == wordId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            (identical(other.correctCount, correctCount) ||
                other.correctCount == correctCount) &&
            (identical(other.incorrectCount, incorrectCount) ||
                other.incorrectCount == incorrectCount) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.easeFactor, easeFactor) ||
                other.easeFactor == easeFactor) &&
            (identical(other.intervalDays, intervalDays) ||
                other.intervalDays == intervalDays) &&
            (identical(other.learnedAt, learnedAt) ||
                other.learnedAt == learnedAt) &&
            (identical(other.lastReviewedAt, lastReviewedAt) ||
                other.lastReviewedAt == lastReviewedAt) &&
            (identical(other.nextReviewAt, nextReviewAt) ||
                other.nextReviewAt == nextReviewAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      wordId,
      status,
      reviewCount,
      correctCount,
      incorrectCount,
      confidence,
      easeFactor,
      intervalDays,
      learnedAt,
      lastReviewedAt,
      nextReviewAt);

  @override
  String toString() {
    return 'WordProgressModel(wordId: $wordId, status: $status, reviewCount: $reviewCount, correctCount: $correctCount, incorrectCount: $incorrectCount, confidence: $confidence, easeFactor: $easeFactor, intervalDays: $intervalDays, learnedAt: $learnedAt, lastReviewedAt: $lastReviewedAt, nextReviewAt: $nextReviewAt)';
  }
}

/// @nodoc
abstract mixin class _$WordProgressModelCopyWith<$Res>
    implements $WordProgressModelCopyWith<$Res> {
  factory _$WordProgressModelCopyWith(
          _WordProgressModel value, $Res Function(_WordProgressModel) _then) =
      __$WordProgressModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String wordId,
      LearningStatus status,
      int reviewCount,
      int correctCount,
      int incorrectCount,
      int confidence,
      double easeFactor,
      int intervalDays,
      DateTime? learnedAt,
      DateTime? lastReviewedAt,
      DateTime? nextReviewAt});
}

/// @nodoc
class __$WordProgressModelCopyWithImpl<$Res>
    implements _$WordProgressModelCopyWith<$Res> {
  __$WordProgressModelCopyWithImpl(this._self, this._then);

  final _WordProgressModel _self;
  final $Res Function(_WordProgressModel) _then;

  /// Create a copy of WordProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? wordId = null,
    Object? status = null,
    Object? reviewCount = null,
    Object? correctCount = null,
    Object? incorrectCount = null,
    Object? confidence = null,
    Object? easeFactor = null,
    Object? intervalDays = null,
    Object? learnedAt = freezed,
    Object? lastReviewedAt = freezed,
    Object? nextReviewAt = freezed,
  }) {
    return _then(_WordProgressModel(
      wordId: null == wordId
          ? _self.wordId
          : wordId // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LearningStatus,
      reviewCount: null == reviewCount
          ? _self.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
      correctCount: null == correctCount
          ? _self.correctCount
          : correctCount // ignore: cast_nullable_to_non_nullable
              as int,
      incorrectCount: null == incorrectCount
          ? _self.incorrectCount
          : incorrectCount // ignore: cast_nullable_to_non_nullable
              as int,
      confidence: null == confidence
          ? _self.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as int,
      easeFactor: null == easeFactor
          ? _self.easeFactor
          : easeFactor // ignore: cast_nullable_to_non_nullable
              as double,
      intervalDays: null == intervalDays
          ? _self.intervalDays
          : intervalDays // ignore: cast_nullable_to_non_nullable
              as int,
      learnedAt: freezed == learnedAt
          ? _self.learnedAt
          : learnedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastReviewedAt: freezed == lastReviewedAt
          ? _self.lastReviewedAt
          : lastReviewedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      nextReviewAt: freezed == nextReviewAt
          ? _self.nextReviewAt
          : nextReviewAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
mixin _$WordSummaryModel {
  String get id;
  String get word;
  String get phonetic;
  String get partOfSpeech;
  String get definition;
  DifficultyLevel get difficulty;
  String get categoryId;
  String get categoryName;
  bool get isBookmarked;
  LearningStatus get status;

  /// Create a copy of WordSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WordSummaryModelCopyWith<WordSummaryModel> get copyWith =>
      _$WordSummaryModelCopyWithImpl<WordSummaryModel>(
          this as WordSummaryModel, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WordSummaryModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.word, word) || other.word == word) &&
            (identical(other.phonetic, phonetic) ||
                other.phonetic == phonetic) &&
            (identical(other.partOfSpeech, partOfSpeech) ||
                other.partOfSpeech == partOfSpeech) &&
            (identical(other.definition, definition) ||
                other.definition == definition) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.isBookmarked, isBookmarked) ||
                other.isBookmarked == isBookmarked) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, word, phonetic, partOfSpeech,
      definition, difficulty, categoryId, categoryName, isBookmarked, status);

  @override
  String toString() {
    return 'WordSummaryModel(id: $id, word: $word, phonetic: $phonetic, partOfSpeech: $partOfSpeech, definition: $definition, difficulty: $difficulty, categoryId: $categoryId, categoryName: $categoryName, isBookmarked: $isBookmarked, status: $status)';
  }
}

/// @nodoc
abstract mixin class $WordSummaryModelCopyWith<$Res> {
  factory $WordSummaryModelCopyWith(
          WordSummaryModel value, $Res Function(WordSummaryModel) _then) =
      _$WordSummaryModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String word,
      String phonetic,
      String partOfSpeech,
      String definition,
      DifficultyLevel difficulty,
      String categoryId,
      String categoryName,
      bool isBookmarked,
      LearningStatus status});
}

/// @nodoc
class _$WordSummaryModelCopyWithImpl<$Res>
    implements $WordSummaryModelCopyWith<$Res> {
  _$WordSummaryModelCopyWithImpl(this._self, this._then);

  final WordSummaryModel _self;
  final $Res Function(WordSummaryModel) _then;

  /// Create a copy of WordSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? word = null,
    Object? phonetic = null,
    Object? partOfSpeech = null,
    Object? definition = null,
    Object? difficulty = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? isBookmarked = null,
    Object? status = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      word: null == word
          ? _self.word
          : word // ignore: cast_nullable_to_non_nullable
              as String,
      phonetic: null == phonetic
          ? _self.phonetic
          : phonetic // ignore: cast_nullable_to_non_nullable
              as String,
      partOfSpeech: null == partOfSpeech
          ? _self.partOfSpeech
          : partOfSpeech // ignore: cast_nullable_to_non_nullable
              as String,
      definition: null == definition
          ? _self.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as String,
      difficulty: null == difficulty
          ? _self.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as DifficultyLevel,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      isBookmarked: null == isBookmarked
          ? _self.isBookmarked
          : isBookmarked // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LearningStatus,
    ));
  }
}

/// Adds pattern-matching-related methods to [WordSummaryModel].
extension WordSummaryModelPatterns on WordSummaryModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_WordSummaryModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordSummaryModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_WordSummaryModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordSummaryModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_WordSummaryModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordSummaryModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String word,
            String phonetic,
            String partOfSpeech,
            String definition,
            DifficultyLevel difficulty,
            String categoryId,
            String categoryName,
            bool isBookmarked,
            LearningStatus status)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordSummaryModel() when $default != null:
        return $default(
            _that.id,
            _that.word,
            _that.phonetic,
            _that.partOfSpeech,
            _that.definition,
            _that.difficulty,
            _that.categoryId,
            _that.categoryName,
            _that.isBookmarked,
            _that.status);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String word,
            String phonetic,
            String partOfSpeech,
            String definition,
            DifficultyLevel difficulty,
            String categoryId,
            String categoryName,
            bool isBookmarked,
            LearningStatus status)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordSummaryModel():
        return $default(
            _that.id,
            _that.word,
            _that.phonetic,
            _that.partOfSpeech,
            _that.definition,
            _that.difficulty,
            _that.categoryId,
            _that.categoryName,
            _that.isBookmarked,
            _that.status);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String word,
            String phonetic,
            String partOfSpeech,
            String definition,
            DifficultyLevel difficulty,
            String categoryId,
            String categoryName,
            bool isBookmarked,
            LearningStatus status)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordSummaryModel() when $default != null:
        return $default(
            _that.id,
            _that.word,
            _that.phonetic,
            _that.partOfSpeech,
            _that.definition,
            _that.difficulty,
            _that.categoryId,
            _that.categoryName,
            _that.isBookmarked,
            _that.status);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _WordSummaryModel implements WordSummaryModel {
  const _WordSummaryModel(
      {required this.id,
      required this.word,
      required this.phonetic,
      required this.partOfSpeech,
      required this.definition,
      required this.difficulty,
      required this.categoryId,
      required this.categoryName,
      this.isBookmarked = false,
      this.status = LearningStatus.newWord});

  @override
  final String id;
  @override
  final String word;
  @override
  final String phonetic;
  @override
  final String partOfSpeech;
  @override
  final String definition;
  @override
  final DifficultyLevel difficulty;
  @override
  final String categoryId;
  @override
  final String categoryName;
  @override
  @JsonKey()
  final bool isBookmarked;
  @override
  @JsonKey()
  final LearningStatus status;

  /// Create a copy of WordSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WordSummaryModelCopyWith<_WordSummaryModel> get copyWith =>
      __$WordSummaryModelCopyWithImpl<_WordSummaryModel>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WordSummaryModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.word, word) || other.word == word) &&
            (identical(other.phonetic, phonetic) ||
                other.phonetic == phonetic) &&
            (identical(other.partOfSpeech, partOfSpeech) ||
                other.partOfSpeech == partOfSpeech) &&
            (identical(other.definition, definition) ||
                other.definition == definition) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.isBookmarked, isBookmarked) ||
                other.isBookmarked == isBookmarked) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, word, phonetic, partOfSpeech,
      definition, difficulty, categoryId, categoryName, isBookmarked, status);

  @override
  String toString() {
    return 'WordSummaryModel(id: $id, word: $word, phonetic: $phonetic, partOfSpeech: $partOfSpeech, definition: $definition, difficulty: $difficulty, categoryId: $categoryId, categoryName: $categoryName, isBookmarked: $isBookmarked, status: $status)';
  }
}

/// @nodoc
abstract mixin class _$WordSummaryModelCopyWith<$Res>
    implements $WordSummaryModelCopyWith<$Res> {
  factory _$WordSummaryModelCopyWith(
          _WordSummaryModel value, $Res Function(_WordSummaryModel) _then) =
      __$WordSummaryModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String word,
      String phonetic,
      String partOfSpeech,
      String definition,
      DifficultyLevel difficulty,
      String categoryId,
      String categoryName,
      bool isBookmarked,
      LearningStatus status});
}

/// @nodoc
class __$WordSummaryModelCopyWithImpl<$Res>
    implements _$WordSummaryModelCopyWith<$Res> {
  __$WordSummaryModelCopyWithImpl(this._self, this._then);

  final _WordSummaryModel _self;
  final $Res Function(_WordSummaryModel) _then;

  /// Create a copy of WordSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? word = null,
    Object? phonetic = null,
    Object? partOfSpeech = null,
    Object? definition = null,
    Object? difficulty = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? isBookmarked = null,
    Object? status = null,
  }) {
    return _then(_WordSummaryModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      word: null == word
          ? _self.word
          : word // ignore: cast_nullable_to_non_nullable
              as String,
      phonetic: null == phonetic
          ? _self.phonetic
          : phonetic // ignore: cast_nullable_to_non_nullable
              as String,
      partOfSpeech: null == partOfSpeech
          ? _self.partOfSpeech
          : partOfSpeech // ignore: cast_nullable_to_non_nullable
              as String,
      definition: null == definition
          ? _self.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as String,
      difficulty: null == difficulty
          ? _self.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as DifficultyLevel,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      isBookmarked: null == isBookmarked
          ? _self.isBookmarked
          : isBookmarked // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as LearningStatus,
    ));
  }
}

/// @nodoc
mixin _$WordDetailModel {
  String get id;
  String get word;
  String get pronunciation;
  String get phonetic;
  String get partOfSpeech;
  String get definition;
  String get detailedMeaning;
  String get usage;
  DifficultyLevel get difficulty;
  String get categoryId;
  String get categoryName;
  String? get audioUrl;
  List<String> get synonyms;
  List<String> get antonyms;
  List<WordPhraseModel> get phrases;
  List<WordExampleModel> get examples;
  bool get isBookmarked;
  WordProgressModel? get progress;

  /// Create a copy of WordDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WordDetailModelCopyWith<WordDetailModel> get copyWith =>
      _$WordDetailModelCopyWithImpl<WordDetailModel>(
          this as WordDetailModel, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WordDetailModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.word, word) || other.word == word) &&
            (identical(other.pronunciation, pronunciation) ||
                other.pronunciation == pronunciation) &&
            (identical(other.phonetic, phonetic) ||
                other.phonetic == phonetic) &&
            (identical(other.partOfSpeech, partOfSpeech) ||
                other.partOfSpeech == partOfSpeech) &&
            (identical(other.definition, definition) ||
                other.definition == definition) &&
            (identical(other.detailedMeaning, detailedMeaning) ||
                other.detailedMeaning == detailedMeaning) &&
            (identical(other.usage, usage) || other.usage == usage) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.audioUrl, audioUrl) ||
                other.audioUrl == audioUrl) &&
            const DeepCollectionEquality().equals(other.synonyms, synonyms) &&
            const DeepCollectionEquality().equals(other.antonyms, antonyms) &&
            const DeepCollectionEquality().equals(other.phrases, phrases) &&
            const DeepCollectionEquality().equals(other.examples, examples) &&
            (identical(other.isBookmarked, isBookmarked) ||
                other.isBookmarked == isBookmarked) &&
            (identical(other.progress, progress) ||
                other.progress == progress));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      word,
      pronunciation,
      phonetic,
      partOfSpeech,
      definition,
      detailedMeaning,
      usage,
      difficulty,
      categoryId,
      categoryName,
      audioUrl,
      const DeepCollectionEquality().hash(synonyms),
      const DeepCollectionEquality().hash(antonyms),
      const DeepCollectionEquality().hash(phrases),
      const DeepCollectionEquality().hash(examples),
      isBookmarked,
      progress);

  @override
  String toString() {
    return 'WordDetailModel(id: $id, word: $word, pronunciation: $pronunciation, phonetic: $phonetic, partOfSpeech: $partOfSpeech, definition: $definition, detailedMeaning: $detailedMeaning, usage: $usage, difficulty: $difficulty, categoryId: $categoryId, categoryName: $categoryName, audioUrl: $audioUrl, synonyms: $synonyms, antonyms: $antonyms, phrases: $phrases, examples: $examples, isBookmarked: $isBookmarked, progress: $progress)';
  }
}

/// @nodoc
abstract mixin class $WordDetailModelCopyWith<$Res> {
  factory $WordDetailModelCopyWith(
          WordDetailModel value, $Res Function(WordDetailModel) _then) =
      _$WordDetailModelCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String word,
      String pronunciation,
      String phonetic,
      String partOfSpeech,
      String definition,
      String detailedMeaning,
      String usage,
      DifficultyLevel difficulty,
      String categoryId,
      String categoryName,
      String? audioUrl,
      List<String> synonyms,
      List<String> antonyms,
      List<WordPhraseModel> phrases,
      List<WordExampleModel> examples,
      bool isBookmarked,
      WordProgressModel? progress});

  $WordProgressModelCopyWith<$Res>? get progress;
}

/// @nodoc
class _$WordDetailModelCopyWithImpl<$Res>
    implements $WordDetailModelCopyWith<$Res> {
  _$WordDetailModelCopyWithImpl(this._self, this._then);

  final WordDetailModel _self;
  final $Res Function(WordDetailModel) _then;

  /// Create a copy of WordDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? word = null,
    Object? pronunciation = null,
    Object? phonetic = null,
    Object? partOfSpeech = null,
    Object? definition = null,
    Object? detailedMeaning = null,
    Object? usage = null,
    Object? difficulty = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? audioUrl = freezed,
    Object? synonyms = null,
    Object? antonyms = null,
    Object? phrases = null,
    Object? examples = null,
    Object? isBookmarked = null,
    Object? progress = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      word: null == word
          ? _self.word
          : word // ignore: cast_nullable_to_non_nullable
              as String,
      pronunciation: null == pronunciation
          ? _self.pronunciation
          : pronunciation // ignore: cast_nullable_to_non_nullable
              as String,
      phonetic: null == phonetic
          ? _self.phonetic
          : phonetic // ignore: cast_nullable_to_non_nullable
              as String,
      partOfSpeech: null == partOfSpeech
          ? _self.partOfSpeech
          : partOfSpeech // ignore: cast_nullable_to_non_nullable
              as String,
      definition: null == definition
          ? _self.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as String,
      detailedMeaning: null == detailedMeaning
          ? _self.detailedMeaning
          : detailedMeaning // ignore: cast_nullable_to_non_nullable
              as String,
      usage: null == usage
          ? _self.usage
          : usage // ignore: cast_nullable_to_non_nullable
              as String,
      difficulty: null == difficulty
          ? _self.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as DifficultyLevel,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      audioUrl: freezed == audioUrl
          ? _self.audioUrl
          : audioUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      synonyms: null == synonyms
          ? _self.synonyms
          : synonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      antonyms: null == antonyms
          ? _self.antonyms
          : antonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      phrases: null == phrases
          ? _self.phrases
          : phrases // ignore: cast_nullable_to_non_nullable
              as List<WordPhraseModel>,
      examples: null == examples
          ? _self.examples
          : examples // ignore: cast_nullable_to_non_nullable
              as List<WordExampleModel>,
      isBookmarked: null == isBookmarked
          ? _self.isBookmarked
          : isBookmarked // ignore: cast_nullable_to_non_nullable
              as bool,
      progress: freezed == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as WordProgressModel?,
    ));
  }

  /// Create a copy of WordDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WordProgressModelCopyWith<$Res>? get progress {
    if (_self.progress == null) {
      return null;
    }

    return $WordProgressModelCopyWith<$Res>(_self.progress!, (value) {
      return _then(_self.copyWith(progress: value));
    });
  }
}

/// Adds pattern-matching-related methods to [WordDetailModel].
extension WordDetailModelPatterns on WordDetailModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_WordDetailModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordDetailModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_WordDetailModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordDetailModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_WordDetailModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordDetailModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String word,
            String pronunciation,
            String phonetic,
            String partOfSpeech,
            String definition,
            String detailedMeaning,
            String usage,
            DifficultyLevel difficulty,
            String categoryId,
            String categoryName,
            String? audioUrl,
            List<String> synonyms,
            List<String> antonyms,
            List<WordPhraseModel> phrases,
            List<WordExampleModel> examples,
            bool isBookmarked,
            WordProgressModel? progress)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WordDetailModel() when $default != null:
        return $default(
            _that.id,
            _that.word,
            _that.pronunciation,
            _that.phonetic,
            _that.partOfSpeech,
            _that.definition,
            _that.detailedMeaning,
            _that.usage,
            _that.difficulty,
            _that.categoryId,
            _that.categoryName,
            _that.audioUrl,
            _that.synonyms,
            _that.antonyms,
            _that.phrases,
            _that.examples,
            _that.isBookmarked,
            _that.progress);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String word,
            String pronunciation,
            String phonetic,
            String partOfSpeech,
            String definition,
            String detailedMeaning,
            String usage,
            DifficultyLevel difficulty,
            String categoryId,
            String categoryName,
            String? audioUrl,
            List<String> synonyms,
            List<String> antonyms,
            List<WordPhraseModel> phrases,
            List<WordExampleModel> examples,
            bool isBookmarked,
            WordProgressModel? progress)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordDetailModel():
        return $default(
            _that.id,
            _that.word,
            _that.pronunciation,
            _that.phonetic,
            _that.partOfSpeech,
            _that.definition,
            _that.detailedMeaning,
            _that.usage,
            _that.difficulty,
            _that.categoryId,
            _that.categoryName,
            _that.audioUrl,
            _that.synonyms,
            _that.antonyms,
            _that.phrases,
            _that.examples,
            _that.isBookmarked,
            _that.progress);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String word,
            String pronunciation,
            String phonetic,
            String partOfSpeech,
            String definition,
            String detailedMeaning,
            String usage,
            DifficultyLevel difficulty,
            String categoryId,
            String categoryName,
            String? audioUrl,
            List<String> synonyms,
            List<String> antonyms,
            List<WordPhraseModel> phrases,
            List<WordExampleModel> examples,
            bool isBookmarked,
            WordProgressModel? progress)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WordDetailModel() when $default != null:
        return $default(
            _that.id,
            _that.word,
            _that.pronunciation,
            _that.phonetic,
            _that.partOfSpeech,
            _that.definition,
            _that.detailedMeaning,
            _that.usage,
            _that.difficulty,
            _that.categoryId,
            _that.categoryName,
            _that.audioUrl,
            _that.synonyms,
            _that.antonyms,
            _that.phrases,
            _that.examples,
            _that.isBookmarked,
            _that.progress);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _WordDetailModel implements WordDetailModel {
  const _WordDetailModel(
      {required this.id,
      required this.word,
      required this.pronunciation,
      required this.phonetic,
      required this.partOfSpeech,
      required this.definition,
      this.detailedMeaning = '',
      required this.usage,
      required this.difficulty,
      required this.categoryId,
      required this.categoryName,
      this.audioUrl,
      final List<String> synonyms = const [],
      final List<String> antonyms = const [],
      final List<WordPhraseModel> phrases = const [],
      final List<WordExampleModel> examples = const [],
      this.isBookmarked = false,
      this.progress})
      : _synonyms = synonyms,
        _antonyms = antonyms,
        _phrases = phrases,
        _examples = examples;

  @override
  final String id;
  @override
  final String word;
  @override
  final String pronunciation;
  @override
  final String phonetic;
  @override
  final String partOfSpeech;
  @override
  final String definition;
  @override
  @JsonKey()
  final String detailedMeaning;
  @override
  final String usage;
  @override
  final DifficultyLevel difficulty;
  @override
  final String categoryId;
  @override
  final String categoryName;
  @override
  final String? audioUrl;
  final List<String> _synonyms;
  @override
  @JsonKey()
  List<String> get synonyms {
    if (_synonyms is EqualUnmodifiableListView) return _synonyms;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_synonyms);
  }

  final List<String> _antonyms;
  @override
  @JsonKey()
  List<String> get antonyms {
    if (_antonyms is EqualUnmodifiableListView) return _antonyms;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_antonyms);
  }

  final List<WordPhraseModel> _phrases;
  @override
  @JsonKey()
  List<WordPhraseModel> get phrases {
    if (_phrases is EqualUnmodifiableListView) return _phrases;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_phrases);
  }

  final List<WordExampleModel> _examples;
  @override
  @JsonKey()
  List<WordExampleModel> get examples {
    if (_examples is EqualUnmodifiableListView) return _examples;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_examples);
  }

  @override
  @JsonKey()
  final bool isBookmarked;
  @override
  final WordProgressModel? progress;

  /// Create a copy of WordDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WordDetailModelCopyWith<_WordDetailModel> get copyWith =>
      __$WordDetailModelCopyWithImpl<_WordDetailModel>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WordDetailModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.word, word) || other.word == word) &&
            (identical(other.pronunciation, pronunciation) ||
                other.pronunciation == pronunciation) &&
            (identical(other.phonetic, phonetic) ||
                other.phonetic == phonetic) &&
            (identical(other.partOfSpeech, partOfSpeech) ||
                other.partOfSpeech == partOfSpeech) &&
            (identical(other.definition, definition) ||
                other.definition == definition) &&
            (identical(other.detailedMeaning, detailedMeaning) ||
                other.detailedMeaning == detailedMeaning) &&
            (identical(other.usage, usage) || other.usage == usage) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.audioUrl, audioUrl) ||
                other.audioUrl == audioUrl) &&
            const DeepCollectionEquality().equals(other._synonyms, _synonyms) &&
            const DeepCollectionEquality().equals(other._antonyms, _antonyms) &&
            const DeepCollectionEquality().equals(other._phrases, _phrases) &&
            const DeepCollectionEquality().equals(other._examples, _examples) &&
            (identical(other.isBookmarked, isBookmarked) ||
                other.isBookmarked == isBookmarked) &&
            (identical(other.progress, progress) ||
                other.progress == progress));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      word,
      pronunciation,
      phonetic,
      partOfSpeech,
      definition,
      detailedMeaning,
      usage,
      difficulty,
      categoryId,
      categoryName,
      audioUrl,
      const DeepCollectionEquality().hash(_synonyms),
      const DeepCollectionEquality().hash(_antonyms),
      const DeepCollectionEquality().hash(_phrases),
      const DeepCollectionEquality().hash(_examples),
      isBookmarked,
      progress);

  @override
  String toString() {
    return 'WordDetailModel(id: $id, word: $word, pronunciation: $pronunciation, phonetic: $phonetic, partOfSpeech: $partOfSpeech, definition: $definition, detailedMeaning: $detailedMeaning, usage: $usage, difficulty: $difficulty, categoryId: $categoryId, categoryName: $categoryName, audioUrl: $audioUrl, synonyms: $synonyms, antonyms: $antonyms, phrases: $phrases, examples: $examples, isBookmarked: $isBookmarked, progress: $progress)';
  }
}

/// @nodoc
abstract mixin class _$WordDetailModelCopyWith<$Res>
    implements $WordDetailModelCopyWith<$Res> {
  factory _$WordDetailModelCopyWith(
          _WordDetailModel value, $Res Function(_WordDetailModel) _then) =
      __$WordDetailModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String word,
      String pronunciation,
      String phonetic,
      String partOfSpeech,
      String definition,
      String detailedMeaning,
      String usage,
      DifficultyLevel difficulty,
      String categoryId,
      String categoryName,
      String? audioUrl,
      List<String> synonyms,
      List<String> antonyms,
      List<WordPhraseModel> phrases,
      List<WordExampleModel> examples,
      bool isBookmarked,
      WordProgressModel? progress});

  @override
  $WordProgressModelCopyWith<$Res>? get progress;
}

/// @nodoc
class __$WordDetailModelCopyWithImpl<$Res>
    implements _$WordDetailModelCopyWith<$Res> {
  __$WordDetailModelCopyWithImpl(this._self, this._then);

  final _WordDetailModel _self;
  final $Res Function(_WordDetailModel) _then;

  /// Create a copy of WordDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? word = null,
    Object? pronunciation = null,
    Object? phonetic = null,
    Object? partOfSpeech = null,
    Object? definition = null,
    Object? detailedMeaning = null,
    Object? usage = null,
    Object? difficulty = null,
    Object? categoryId = null,
    Object? categoryName = null,
    Object? audioUrl = freezed,
    Object? synonyms = null,
    Object? antonyms = null,
    Object? phrases = null,
    Object? examples = null,
    Object? isBookmarked = null,
    Object? progress = freezed,
  }) {
    return _then(_WordDetailModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      word: null == word
          ? _self.word
          : word // ignore: cast_nullable_to_non_nullable
              as String,
      pronunciation: null == pronunciation
          ? _self.pronunciation
          : pronunciation // ignore: cast_nullable_to_non_nullable
              as String,
      phonetic: null == phonetic
          ? _self.phonetic
          : phonetic // ignore: cast_nullable_to_non_nullable
              as String,
      partOfSpeech: null == partOfSpeech
          ? _self.partOfSpeech
          : partOfSpeech // ignore: cast_nullable_to_non_nullable
              as String,
      definition: null == definition
          ? _self.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as String,
      detailedMeaning: null == detailedMeaning
          ? _self.detailedMeaning
          : detailedMeaning // ignore: cast_nullable_to_non_nullable
              as String,
      usage: null == usage
          ? _self.usage
          : usage // ignore: cast_nullable_to_non_nullable
              as String,
      difficulty: null == difficulty
          ? _self.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as DifficultyLevel,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _self.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      audioUrl: freezed == audioUrl
          ? _self.audioUrl
          : audioUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      synonyms: null == synonyms
          ? _self._synonyms
          : synonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      antonyms: null == antonyms
          ? _self._antonyms
          : antonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      phrases: null == phrases
          ? _self._phrases
          : phrases // ignore: cast_nullable_to_non_nullable
              as List<WordPhraseModel>,
      examples: null == examples
          ? _self._examples
          : examples // ignore: cast_nullable_to_non_nullable
              as List<WordExampleModel>,
      isBookmarked: null == isBookmarked
          ? _self.isBookmarked
          : isBookmarked // ignore: cast_nullable_to_non_nullable
              as bool,
      progress: freezed == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as WordProgressModel?,
    ));
  }

  /// Create a copy of WordDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WordProgressModelCopyWith<$Res>? get progress {
    if (_self.progress == null) {
      return null;
    }

    return $WordProgressModelCopyWith<$Res>(_self.progress!, (value) {
      return _then(_self.copyWith(progress: value));
    });
  }
}

// dart format on
