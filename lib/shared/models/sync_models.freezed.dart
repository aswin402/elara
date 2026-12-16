// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RemoteContentMetadata {
  @JsonKey(name: 'content_version')
  int get contentVersion;
  @JsonKey(name: 'updated_at')
  DateTime get updatedAt;
  @JsonKey(name: 'min_schema_version')
  int get minSchemaVersion;

  /// Create a copy of RemoteContentMetadata
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RemoteContentMetadataCopyWith<RemoteContentMetadata> get copyWith =>
      _$RemoteContentMetadataCopyWithImpl<RemoteContentMetadata>(
          this as RemoteContentMetadata, _$identity);

  /// Serializes this RemoteContentMetadata to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RemoteContentMetadata &&
            (identical(other.contentVersion, contentVersion) ||
                other.contentVersion == contentVersion) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.minSchemaVersion, minSchemaVersion) ||
                other.minSchemaVersion == minSchemaVersion));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, contentVersion, updatedAt, minSchemaVersion);

  @override
  String toString() {
    return 'RemoteContentMetadata(contentVersion: $contentVersion, updatedAt: $updatedAt, minSchemaVersion: $minSchemaVersion)';
  }
}

/// @nodoc
abstract mixin class $RemoteContentMetadataCopyWith<$Res> {
  factory $RemoteContentMetadataCopyWith(RemoteContentMetadata value,
          $Res Function(RemoteContentMetadata) _then) =
      _$RemoteContentMetadataCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'content_version') int contentVersion,
      @JsonKey(name: 'updated_at') DateTime updatedAt,
      @JsonKey(name: 'min_schema_version') int minSchemaVersion});
}

/// @nodoc
class _$RemoteContentMetadataCopyWithImpl<$Res>
    implements $RemoteContentMetadataCopyWith<$Res> {
  _$RemoteContentMetadataCopyWithImpl(this._self, this._then);

  final RemoteContentMetadata _self;
  final $Res Function(RemoteContentMetadata) _then;

  /// Create a copy of RemoteContentMetadata
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? contentVersion = null,
    Object? updatedAt = null,
    Object? minSchemaVersion = null,
  }) {
    return _then(_self.copyWith(
      contentVersion: null == contentVersion
          ? _self.contentVersion
          : contentVersion // ignore: cast_nullable_to_non_nullable
              as int,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      minSchemaVersion: null == minSchemaVersion
          ? _self.minSchemaVersion
          : minSchemaVersion // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [RemoteContentMetadata].
extension RemoteContentMetadataPatterns on RemoteContentMetadata {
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
    TResult Function(_RemoteContentMetadata value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteContentMetadata() when $default != null:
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
    TResult Function(_RemoteContentMetadata value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteContentMetadata():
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
    TResult? Function(_RemoteContentMetadata value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteContentMetadata() when $default != null:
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
            @JsonKey(name: 'content_version') int contentVersion,
            @JsonKey(name: 'updated_at') DateTime updatedAt,
            @JsonKey(name: 'min_schema_version') int minSchemaVersion)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteContentMetadata() when $default != null:
        return $default(
            _that.contentVersion, _that.updatedAt, _that.minSchemaVersion);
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
            @JsonKey(name: 'content_version') int contentVersion,
            @JsonKey(name: 'updated_at') DateTime updatedAt,
            @JsonKey(name: 'min_schema_version') int minSchemaVersion)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteContentMetadata():
        return $default(
            _that.contentVersion, _that.updatedAt, _that.minSchemaVersion);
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
            @JsonKey(name: 'content_version') int contentVersion,
            @JsonKey(name: 'updated_at') DateTime updatedAt,
            @JsonKey(name: 'min_schema_version') int minSchemaVersion)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteContentMetadata() when $default != null:
        return $default(
            _that.contentVersion, _that.updatedAt, _that.minSchemaVersion);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RemoteContentMetadata implements RemoteContentMetadata {
  const _RemoteContentMetadata(
      {@JsonKey(name: 'content_version') required this.contentVersion,
      @JsonKey(name: 'updated_at') required this.updatedAt,
      @JsonKey(name: 'min_schema_version') this.minSchemaVersion = 1});
  factory _RemoteContentMetadata.fromJson(Map<String, dynamic> json) =>
      _$RemoteContentMetadataFromJson(json);

  @override
  @JsonKey(name: 'content_version')
  final int contentVersion;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @override
  @JsonKey(name: 'min_schema_version')
  final int minSchemaVersion;

  /// Create a copy of RemoteContentMetadata
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RemoteContentMetadataCopyWith<_RemoteContentMetadata> get copyWith =>
      __$RemoteContentMetadataCopyWithImpl<_RemoteContentMetadata>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RemoteContentMetadataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RemoteContentMetadata &&
            (identical(other.contentVersion, contentVersion) ||
                other.contentVersion == contentVersion) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.minSchemaVersion, minSchemaVersion) ||
                other.minSchemaVersion == minSchemaVersion));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, contentVersion, updatedAt, minSchemaVersion);

  @override
  String toString() {
    return 'RemoteContentMetadata(contentVersion: $contentVersion, updatedAt: $updatedAt, minSchemaVersion: $minSchemaVersion)';
  }
}

/// @nodoc
abstract mixin class _$RemoteContentMetadataCopyWith<$Res>
    implements $RemoteContentMetadataCopyWith<$Res> {
  factory _$RemoteContentMetadataCopyWith(_RemoteContentMetadata value,
          $Res Function(_RemoteContentMetadata) _then) =
      __$RemoteContentMetadataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'content_version') int contentVersion,
      @JsonKey(name: 'updated_at') DateTime updatedAt,
      @JsonKey(name: 'min_schema_version') int minSchemaVersion});
}

/// @nodoc
class __$RemoteContentMetadataCopyWithImpl<$Res>
    implements _$RemoteContentMetadataCopyWith<$Res> {
  __$RemoteContentMetadataCopyWithImpl(this._self, this._then);

  final _RemoteContentMetadata _self;
  final $Res Function(_RemoteContentMetadata) _then;

  /// Create a copy of RemoteContentMetadata
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? contentVersion = null,
    Object? updatedAt = null,
    Object? minSchemaVersion = null,
  }) {
    return _then(_RemoteContentMetadata(
      contentVersion: null == contentVersion
          ? _self.contentVersion
          : contentVersion // ignore: cast_nullable_to_non_nullable
              as int,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      minSchemaVersion: null == minSchemaVersion
          ? _self.minSchemaVersion
          : minSchemaVersion // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$RemoteCategoryDto {
  String get id;
  String get name;
  String get description;
  @JsonKey(name: 'sort_order')
  int get sortOrder;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;
  @JsonKey(name: 'deleted_at')
  DateTime? get deletedAt;

  /// Create a copy of RemoteCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RemoteCategoryDtoCopyWith<RemoteCategoryDto> get copyWith =>
      _$RemoteCategoryDtoCopyWithImpl<RemoteCategoryDto>(
          this as RemoteCategoryDto, _$identity);

  /// Serializes this RemoteCategoryDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RemoteCategoryDto &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, description, sortOrder, updatedAt, deletedAt);

  @override
  String toString() {
    return 'RemoteCategoryDto(id: $id, name: $name, description: $description, sortOrder: $sortOrder, updatedAt: $updatedAt, deletedAt: $deletedAt)';
  }
}

/// @nodoc
abstract mixin class $RemoteCategoryDtoCopyWith<$Res> {
  factory $RemoteCategoryDtoCopyWith(
          RemoteCategoryDto value, $Res Function(RemoteCategoryDto) _then) =
      _$RemoteCategoryDtoCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      @JsonKey(name: 'sort_order') int sortOrder,
      @JsonKey(name: 'updated_at') DateTime? updatedAt,
      @JsonKey(name: 'deleted_at') DateTime? deletedAt});
}

/// @nodoc
class _$RemoteCategoryDtoCopyWithImpl<$Res>
    implements $RemoteCategoryDtoCopyWith<$Res> {
  _$RemoteCategoryDtoCopyWithImpl(this._self, this._then);

  final RemoteCategoryDto _self;
  final $Res Function(RemoteCategoryDto) _then;

  /// Create a copy of RemoteCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? sortOrder = null,
    Object? updatedAt = freezed,
    Object? deletedAt = freezed,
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
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deletedAt: freezed == deletedAt
          ? _self.deletedAt
          : deletedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// Adds pattern-matching-related methods to [RemoteCategoryDto].
extension RemoteCategoryDtoPatterns on RemoteCategoryDto {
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
    TResult Function(_RemoteCategoryDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteCategoryDto() when $default != null:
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
    TResult Function(_RemoteCategoryDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteCategoryDto():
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
    TResult? Function(_RemoteCategoryDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteCategoryDto() when $default != null:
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
            String name,
            String description,
            @JsonKey(name: 'sort_order') int sortOrder,
            @JsonKey(name: 'updated_at') DateTime? updatedAt,
            @JsonKey(name: 'deleted_at') DateTime? deletedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteCategoryDto() when $default != null:
        return $default(_that.id, _that.name, _that.description,
            _that.sortOrder, _that.updatedAt, _that.deletedAt);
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
            String name,
            String description,
            @JsonKey(name: 'sort_order') int sortOrder,
            @JsonKey(name: 'updated_at') DateTime? updatedAt,
            @JsonKey(name: 'deleted_at') DateTime? deletedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteCategoryDto():
        return $default(_that.id, _that.name, _that.description,
            _that.sortOrder, _that.updatedAt, _that.deletedAt);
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
            String name,
            String description,
            @JsonKey(name: 'sort_order') int sortOrder,
            @JsonKey(name: 'updated_at') DateTime? updatedAt,
            @JsonKey(name: 'deleted_at') DateTime? deletedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteCategoryDto() when $default != null:
        return $default(_that.id, _that.name, _that.description,
            _that.sortOrder, _that.updatedAt, _that.deletedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RemoteCategoryDto implements RemoteCategoryDto {
  const _RemoteCategoryDto(
      {required this.id,
      required this.name,
      this.description = '',
      @JsonKey(name: 'sort_order') this.sortOrder = 0,
      @JsonKey(name: 'updated_at') this.updatedAt,
      @JsonKey(name: 'deleted_at') this.deletedAt});
  factory _RemoteCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$RemoteCategoryDtoFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  @JsonKey()
  final String description;
  @override
  @JsonKey(name: 'sort_order')
  final int sortOrder;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @override
  @JsonKey(name: 'deleted_at')
  final DateTime? deletedAt;

  /// Create a copy of RemoteCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RemoteCategoryDtoCopyWith<_RemoteCategoryDto> get copyWith =>
      __$RemoteCategoryDtoCopyWithImpl<_RemoteCategoryDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RemoteCategoryDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RemoteCategoryDto &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, description, sortOrder, updatedAt, deletedAt);

  @override
  String toString() {
    return 'RemoteCategoryDto(id: $id, name: $name, description: $description, sortOrder: $sortOrder, updatedAt: $updatedAt, deletedAt: $deletedAt)';
  }
}

/// @nodoc
abstract mixin class _$RemoteCategoryDtoCopyWith<$Res>
    implements $RemoteCategoryDtoCopyWith<$Res> {
  factory _$RemoteCategoryDtoCopyWith(
          _RemoteCategoryDto value, $Res Function(_RemoteCategoryDto) _then) =
      __$RemoteCategoryDtoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      @JsonKey(name: 'sort_order') int sortOrder,
      @JsonKey(name: 'updated_at') DateTime? updatedAt,
      @JsonKey(name: 'deleted_at') DateTime? deletedAt});
}

/// @nodoc
class __$RemoteCategoryDtoCopyWithImpl<$Res>
    implements _$RemoteCategoryDtoCopyWith<$Res> {
  __$RemoteCategoryDtoCopyWithImpl(this._self, this._then);

  final _RemoteCategoryDto _self;
  final $Res Function(_RemoteCategoryDto) _then;

  /// Create a copy of RemoteCategoryDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? sortOrder = null,
    Object? updatedAt = freezed,
    Object? deletedAt = freezed,
  }) {
    return _then(_RemoteCategoryDto(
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
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deletedAt: freezed == deletedAt
          ? _self.deletedAt
          : deletedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
mixin _$RemoteExampleDto {
  String get id;
  String get sentence;
  String get explanation;

  /// Create a copy of RemoteExampleDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RemoteExampleDtoCopyWith<RemoteExampleDto> get copyWith =>
      _$RemoteExampleDtoCopyWithImpl<RemoteExampleDto>(
          this as RemoteExampleDto, _$identity);

  /// Serializes this RemoteExampleDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RemoteExampleDto &&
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
    return 'RemoteExampleDto(id: $id, sentence: $sentence, explanation: $explanation)';
  }
}

/// @nodoc
abstract mixin class $RemoteExampleDtoCopyWith<$Res> {
  factory $RemoteExampleDtoCopyWith(
          RemoteExampleDto value, $Res Function(RemoteExampleDto) _then) =
      _$RemoteExampleDtoCopyWithImpl;
  @useResult
  $Res call({String id, String sentence, String explanation});
}

/// @nodoc
class _$RemoteExampleDtoCopyWithImpl<$Res>
    implements $RemoteExampleDtoCopyWith<$Res> {
  _$RemoteExampleDtoCopyWithImpl(this._self, this._then);

  final RemoteExampleDto _self;
  final $Res Function(RemoteExampleDto) _then;

  /// Create a copy of RemoteExampleDto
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

/// Adds pattern-matching-related methods to [RemoteExampleDto].
extension RemoteExampleDtoPatterns on RemoteExampleDto {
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
    TResult Function(_RemoteExampleDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteExampleDto() when $default != null:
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
    TResult Function(_RemoteExampleDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteExampleDto():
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
    TResult? Function(_RemoteExampleDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteExampleDto() when $default != null:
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
      case _RemoteExampleDto() when $default != null:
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
      case _RemoteExampleDto():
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
      case _RemoteExampleDto() when $default != null:
        return $default(_that.id, _that.sentence, _that.explanation);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RemoteExampleDto implements RemoteExampleDto {
  const _RemoteExampleDto(
      {required this.id, required this.sentence, this.explanation = ''});
  factory _RemoteExampleDto.fromJson(Map<String, dynamic> json) =>
      _$RemoteExampleDtoFromJson(json);

  @override
  final String id;
  @override
  final String sentence;
  @override
  @JsonKey()
  final String explanation;

  /// Create a copy of RemoteExampleDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RemoteExampleDtoCopyWith<_RemoteExampleDto> get copyWith =>
      __$RemoteExampleDtoCopyWithImpl<_RemoteExampleDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RemoteExampleDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RemoteExampleDto &&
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
    return 'RemoteExampleDto(id: $id, sentence: $sentence, explanation: $explanation)';
  }
}

/// @nodoc
abstract mixin class _$RemoteExampleDtoCopyWith<$Res>
    implements $RemoteExampleDtoCopyWith<$Res> {
  factory _$RemoteExampleDtoCopyWith(
          _RemoteExampleDto value, $Res Function(_RemoteExampleDto) _then) =
      __$RemoteExampleDtoCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String sentence, String explanation});
}

/// @nodoc
class __$RemoteExampleDtoCopyWithImpl<$Res>
    implements _$RemoteExampleDtoCopyWith<$Res> {
  __$RemoteExampleDtoCopyWithImpl(this._self, this._then);

  final _RemoteExampleDto _self;
  final $Res Function(_RemoteExampleDto) _then;

  /// Create a copy of RemoteExampleDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? sentence = null,
    Object? explanation = null,
  }) {
    return _then(_RemoteExampleDto(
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
mixin _$RemotePhraseDto {
  String get id;
  String get phrase;
  String get meaning;
  String get example;

  /// Create a copy of RemotePhraseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RemotePhraseDtoCopyWith<RemotePhraseDto> get copyWith =>
      _$RemotePhraseDtoCopyWithImpl<RemotePhraseDto>(
          this as RemotePhraseDto, _$identity);

  /// Serializes this RemotePhraseDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RemotePhraseDto &&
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
    return 'RemotePhraseDto(id: $id, phrase: $phrase, meaning: $meaning, example: $example)';
  }
}

/// @nodoc
abstract mixin class $RemotePhraseDtoCopyWith<$Res> {
  factory $RemotePhraseDtoCopyWith(
          RemotePhraseDto value, $Res Function(RemotePhraseDto) _then) =
      _$RemotePhraseDtoCopyWithImpl;
  @useResult
  $Res call({String id, String phrase, String meaning, String example});
}

/// @nodoc
class _$RemotePhraseDtoCopyWithImpl<$Res>
    implements $RemotePhraseDtoCopyWith<$Res> {
  _$RemotePhraseDtoCopyWithImpl(this._self, this._then);

  final RemotePhraseDto _self;
  final $Res Function(RemotePhraseDto) _then;

  /// Create a copy of RemotePhraseDto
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

/// Adds pattern-matching-related methods to [RemotePhraseDto].
extension RemotePhraseDtoPatterns on RemotePhraseDto {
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
    TResult Function(_RemotePhraseDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemotePhraseDto() when $default != null:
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
    TResult Function(_RemotePhraseDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemotePhraseDto():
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
    TResult? Function(_RemotePhraseDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemotePhraseDto() when $default != null:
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
      case _RemotePhraseDto() when $default != null:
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
      case _RemotePhraseDto():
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
      case _RemotePhraseDto() when $default != null:
        return $default(_that.id, _that.phrase, _that.meaning, _that.example);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RemotePhraseDto implements RemotePhraseDto {
  const _RemotePhraseDto(
      {required this.id,
      required this.phrase,
      this.meaning = '',
      this.example = ''});
  factory _RemotePhraseDto.fromJson(Map<String, dynamic> json) =>
      _$RemotePhraseDtoFromJson(json);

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

  /// Create a copy of RemotePhraseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RemotePhraseDtoCopyWith<_RemotePhraseDto> get copyWith =>
      __$RemotePhraseDtoCopyWithImpl<_RemotePhraseDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RemotePhraseDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RemotePhraseDto &&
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
    return 'RemotePhraseDto(id: $id, phrase: $phrase, meaning: $meaning, example: $example)';
  }
}

/// @nodoc
abstract mixin class _$RemotePhraseDtoCopyWith<$Res>
    implements $RemotePhraseDtoCopyWith<$Res> {
  factory _$RemotePhraseDtoCopyWith(
          _RemotePhraseDto value, $Res Function(_RemotePhraseDto) _then) =
      __$RemotePhraseDtoCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String phrase, String meaning, String example});
}

/// @nodoc
class __$RemotePhraseDtoCopyWithImpl<$Res>
    implements _$RemotePhraseDtoCopyWith<$Res> {
  __$RemotePhraseDtoCopyWithImpl(this._self, this._then);

  final _RemotePhraseDto _self;
  final $Res Function(_RemotePhraseDto) _then;

  /// Create a copy of RemotePhraseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? phrase = null,
    Object? meaning = null,
    Object? example = null,
  }) {
    return _then(_RemotePhraseDto(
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
mixin _$RemoteWordDto {
  String get id;
  String get word;
  String get pronunciation;
  String get phonetic;
  @JsonKey(name: 'part_of_speech')
  String get partOfSpeech;
  String get definition;
  @JsonKey(name: 'detailed_meaning')
  String get detailedMeaning;
  String get usage;
  String get difficulty;
  @JsonKey(name: 'category_id')
  String get categoryId;
  @JsonKey(name: 'audio_url')
  String? get audioUrl;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;
  bool get published;
  @JsonKey(name: 'deleted_at')
  DateTime? get deletedAt;
  List<String> get synonyms;
  List<String> get antonyms;
  List<RemoteExampleDto> get examples;
  List<RemotePhraseDto> get phrases;

  /// Create a copy of RemoteWordDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RemoteWordDtoCopyWith<RemoteWordDto> get copyWith =>
      _$RemoteWordDtoCopyWithImpl<RemoteWordDto>(
          this as RemoteWordDto, _$identity);

  /// Serializes this RemoteWordDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RemoteWordDto &&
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
            (identical(other.audioUrl, audioUrl) ||
                other.audioUrl == audioUrl) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.published, published) ||
                other.published == published) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt) &&
            const DeepCollectionEquality().equals(other.synonyms, synonyms) &&
            const DeepCollectionEquality().equals(other.antonyms, antonyms) &&
            const DeepCollectionEquality().equals(other.examples, examples) &&
            const DeepCollectionEquality().equals(other.phrases, phrases));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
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
        audioUrl,
        createdAt,
        updatedAt,
        published,
        deletedAt,
        const DeepCollectionEquality().hash(synonyms),
        const DeepCollectionEquality().hash(antonyms),
        const DeepCollectionEquality().hash(examples),
        const DeepCollectionEquality().hash(phrases)
      ]);

  @override
  String toString() {
    return 'RemoteWordDto(id: $id, word: $word, pronunciation: $pronunciation, phonetic: $phonetic, partOfSpeech: $partOfSpeech, definition: $definition, detailedMeaning: $detailedMeaning, usage: $usage, difficulty: $difficulty, categoryId: $categoryId, audioUrl: $audioUrl, createdAt: $createdAt, updatedAt: $updatedAt, published: $published, deletedAt: $deletedAt, synonyms: $synonyms, antonyms: $antonyms, examples: $examples, phrases: $phrases)';
  }
}

/// @nodoc
abstract mixin class $RemoteWordDtoCopyWith<$Res> {
  factory $RemoteWordDtoCopyWith(
          RemoteWordDto value, $Res Function(RemoteWordDto) _then) =
      _$RemoteWordDtoCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String word,
      String pronunciation,
      String phonetic,
      @JsonKey(name: 'part_of_speech') String partOfSpeech,
      String definition,
      @JsonKey(name: 'detailed_meaning') String detailedMeaning,
      String usage,
      String difficulty,
      @JsonKey(name: 'category_id') String categoryId,
      @JsonKey(name: 'audio_url') String? audioUrl,
      @JsonKey(name: 'created_at') DateTime? createdAt,
      @JsonKey(name: 'updated_at') DateTime? updatedAt,
      bool published,
      @JsonKey(name: 'deleted_at') DateTime? deletedAt,
      List<String> synonyms,
      List<String> antonyms,
      List<RemoteExampleDto> examples,
      List<RemotePhraseDto> phrases});
}

/// @nodoc
class _$RemoteWordDtoCopyWithImpl<$Res>
    implements $RemoteWordDtoCopyWith<$Res> {
  _$RemoteWordDtoCopyWithImpl(this._self, this._then);

  final RemoteWordDto _self;
  final $Res Function(RemoteWordDto) _then;

  /// Create a copy of RemoteWordDto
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
    Object? audioUrl = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? published = null,
    Object? deletedAt = freezed,
    Object? synonyms = null,
    Object? antonyms = null,
    Object? examples = null,
    Object? phrases = null,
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
              as String,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      audioUrl: freezed == audioUrl
          ? _self.audioUrl
          : audioUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      published: null == published
          ? _self.published
          : published // ignore: cast_nullable_to_non_nullable
              as bool,
      deletedAt: freezed == deletedAt
          ? _self.deletedAt
          : deletedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      synonyms: null == synonyms
          ? _self.synonyms
          : synonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      antonyms: null == antonyms
          ? _self.antonyms
          : antonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      examples: null == examples
          ? _self.examples
          : examples // ignore: cast_nullable_to_non_nullable
              as List<RemoteExampleDto>,
      phrases: null == phrases
          ? _self.phrases
          : phrases // ignore: cast_nullable_to_non_nullable
              as List<RemotePhraseDto>,
    ));
  }
}

/// Adds pattern-matching-related methods to [RemoteWordDto].
extension RemoteWordDtoPatterns on RemoteWordDto {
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
    TResult Function(_RemoteWordDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteWordDto() when $default != null:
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
    TResult Function(_RemoteWordDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteWordDto():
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
    TResult? Function(_RemoteWordDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteWordDto() when $default != null:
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
            @JsonKey(name: 'part_of_speech') String partOfSpeech,
            String definition,
            @JsonKey(name: 'detailed_meaning') String detailedMeaning,
            String usage,
            String difficulty,
            @JsonKey(name: 'category_id') String categoryId,
            @JsonKey(name: 'audio_url') String? audioUrl,
            @JsonKey(name: 'created_at') DateTime? createdAt,
            @JsonKey(name: 'updated_at') DateTime? updatedAt,
            bool published,
            @JsonKey(name: 'deleted_at') DateTime? deletedAt,
            List<String> synonyms,
            List<String> antonyms,
            List<RemoteExampleDto> examples,
            List<RemotePhraseDto> phrases)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RemoteWordDto() when $default != null:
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
            _that.audioUrl,
            _that.createdAt,
            _that.updatedAt,
            _that.published,
            _that.deletedAt,
            _that.synonyms,
            _that.antonyms,
            _that.examples,
            _that.phrases);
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
            @JsonKey(name: 'part_of_speech') String partOfSpeech,
            String definition,
            @JsonKey(name: 'detailed_meaning') String detailedMeaning,
            String usage,
            String difficulty,
            @JsonKey(name: 'category_id') String categoryId,
            @JsonKey(name: 'audio_url') String? audioUrl,
            @JsonKey(name: 'created_at') DateTime? createdAt,
            @JsonKey(name: 'updated_at') DateTime? updatedAt,
            bool published,
            @JsonKey(name: 'deleted_at') DateTime? deletedAt,
            List<String> synonyms,
            List<String> antonyms,
            List<RemoteExampleDto> examples,
            List<RemotePhraseDto> phrases)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteWordDto():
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
            _that.audioUrl,
            _that.createdAt,
            _that.updatedAt,
            _that.published,
            _that.deletedAt,
            _that.synonyms,
            _that.antonyms,
            _that.examples,
            _that.phrases);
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
            @JsonKey(name: 'part_of_speech') String partOfSpeech,
            String definition,
            @JsonKey(name: 'detailed_meaning') String detailedMeaning,
            String usage,
            String difficulty,
            @JsonKey(name: 'category_id') String categoryId,
            @JsonKey(name: 'audio_url') String? audioUrl,
            @JsonKey(name: 'created_at') DateTime? createdAt,
            @JsonKey(name: 'updated_at') DateTime? updatedAt,
            bool published,
            @JsonKey(name: 'deleted_at') DateTime? deletedAt,
            List<String> synonyms,
            List<String> antonyms,
            List<RemoteExampleDto> examples,
            List<RemotePhraseDto> phrases)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RemoteWordDto() when $default != null:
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
            _that.audioUrl,
            _that.createdAt,
            _that.updatedAt,
            _that.published,
            _that.deletedAt,
            _that.synonyms,
            _that.antonyms,
            _that.examples,
            _that.phrases);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RemoteWordDto implements RemoteWordDto {
  const _RemoteWordDto(
      {required this.id,
      required this.word,
      this.pronunciation = '',
      this.phonetic = '',
      @JsonKey(name: 'part_of_speech') this.partOfSpeech = '',
      required this.definition,
      @JsonKey(name: 'detailed_meaning') this.detailedMeaning = '',
      this.usage = '',
      this.difficulty = 'intermediate',
      @JsonKey(name: 'category_id') required this.categoryId,
      @JsonKey(name: 'audio_url') this.audioUrl,
      @JsonKey(name: 'created_at') this.createdAt,
      @JsonKey(name: 'updated_at') this.updatedAt,
      this.published = true,
      @JsonKey(name: 'deleted_at') this.deletedAt,
      final List<String> synonyms = const [],
      final List<String> antonyms = const [],
      final List<RemoteExampleDto> examples = const [],
      final List<RemotePhraseDto> phrases = const []})
      : _synonyms = synonyms,
        _antonyms = antonyms,
        _examples = examples,
        _phrases = phrases;
  factory _RemoteWordDto.fromJson(Map<String, dynamic> json) =>
      _$RemoteWordDtoFromJson(json);

  @override
  final String id;
  @override
  final String word;
  @override
  @JsonKey()
  final String pronunciation;
  @override
  @JsonKey()
  final String phonetic;
  @override
  @JsonKey(name: 'part_of_speech')
  final String partOfSpeech;
  @override
  final String definition;
  @override
  @JsonKey(name: 'detailed_meaning')
  final String detailedMeaning;
  @override
  @JsonKey()
  final String usage;
  @override
  @JsonKey()
  final String difficulty;
  @override
  @JsonKey(name: 'category_id')
  final String categoryId;
  @override
  @JsonKey(name: 'audio_url')
  final String? audioUrl;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @override
  @JsonKey()
  final bool published;
  @override
  @JsonKey(name: 'deleted_at')
  final DateTime? deletedAt;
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

  final List<RemoteExampleDto> _examples;
  @override
  @JsonKey()
  List<RemoteExampleDto> get examples {
    if (_examples is EqualUnmodifiableListView) return _examples;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_examples);
  }

  final List<RemotePhraseDto> _phrases;
  @override
  @JsonKey()
  List<RemotePhraseDto> get phrases {
    if (_phrases is EqualUnmodifiableListView) return _phrases;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_phrases);
  }

  /// Create a copy of RemoteWordDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RemoteWordDtoCopyWith<_RemoteWordDto> get copyWith =>
      __$RemoteWordDtoCopyWithImpl<_RemoteWordDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RemoteWordDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RemoteWordDto &&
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
            (identical(other.audioUrl, audioUrl) ||
                other.audioUrl == audioUrl) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.published, published) ||
                other.published == published) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt) &&
            const DeepCollectionEquality().equals(other._synonyms, _synonyms) &&
            const DeepCollectionEquality().equals(other._antonyms, _antonyms) &&
            const DeepCollectionEquality().equals(other._examples, _examples) &&
            const DeepCollectionEquality().equals(other._phrases, _phrases));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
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
        audioUrl,
        createdAt,
        updatedAt,
        published,
        deletedAt,
        const DeepCollectionEquality().hash(_synonyms),
        const DeepCollectionEquality().hash(_antonyms),
        const DeepCollectionEquality().hash(_examples),
        const DeepCollectionEquality().hash(_phrases)
      ]);

  @override
  String toString() {
    return 'RemoteWordDto(id: $id, word: $word, pronunciation: $pronunciation, phonetic: $phonetic, partOfSpeech: $partOfSpeech, definition: $definition, detailedMeaning: $detailedMeaning, usage: $usage, difficulty: $difficulty, categoryId: $categoryId, audioUrl: $audioUrl, createdAt: $createdAt, updatedAt: $updatedAt, published: $published, deletedAt: $deletedAt, synonyms: $synonyms, antonyms: $antonyms, examples: $examples, phrases: $phrases)';
  }
}

/// @nodoc
abstract mixin class _$RemoteWordDtoCopyWith<$Res>
    implements $RemoteWordDtoCopyWith<$Res> {
  factory _$RemoteWordDtoCopyWith(
          _RemoteWordDto value, $Res Function(_RemoteWordDto) _then) =
      __$RemoteWordDtoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String word,
      String pronunciation,
      String phonetic,
      @JsonKey(name: 'part_of_speech') String partOfSpeech,
      String definition,
      @JsonKey(name: 'detailed_meaning') String detailedMeaning,
      String usage,
      String difficulty,
      @JsonKey(name: 'category_id') String categoryId,
      @JsonKey(name: 'audio_url') String? audioUrl,
      @JsonKey(name: 'created_at') DateTime? createdAt,
      @JsonKey(name: 'updated_at') DateTime? updatedAt,
      bool published,
      @JsonKey(name: 'deleted_at') DateTime? deletedAt,
      List<String> synonyms,
      List<String> antonyms,
      List<RemoteExampleDto> examples,
      List<RemotePhraseDto> phrases});
}

/// @nodoc
class __$RemoteWordDtoCopyWithImpl<$Res>
    implements _$RemoteWordDtoCopyWith<$Res> {
  __$RemoteWordDtoCopyWithImpl(this._self, this._then);

  final _RemoteWordDto _self;
  final $Res Function(_RemoteWordDto) _then;

  /// Create a copy of RemoteWordDto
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
    Object? audioUrl = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? published = null,
    Object? deletedAt = freezed,
    Object? synonyms = null,
    Object? antonyms = null,
    Object? examples = null,
    Object? phrases = null,
  }) {
    return _then(_RemoteWordDto(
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
              as String,
      categoryId: null == categoryId
          ? _self.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      audioUrl: freezed == audioUrl
          ? _self.audioUrl
          : audioUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      published: null == published
          ? _self.published
          : published // ignore: cast_nullable_to_non_nullable
              as bool,
      deletedAt: freezed == deletedAt
          ? _self.deletedAt
          : deletedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      synonyms: null == synonyms
          ? _self._synonyms
          : synonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      antonyms: null == antonyms
          ? _self._antonyms
          : antonyms // ignore: cast_nullable_to_non_nullable
              as List<String>,
      examples: null == examples
          ? _self._examples
          : examples // ignore: cast_nullable_to_non_nullable
              as List<RemoteExampleDto>,
      phrases: null == phrases
          ? _self._phrases
          : phrases // ignore: cast_nullable_to_non_nullable
              as List<RemotePhraseDto>,
    ));
  }
}

/// @nodoc
mixin _$SyncResult {
  SyncStatus get status;
  String get message;
  int get categoriesUpserted;
  int get wordsUpserted;
  int get wordsUnpublished;
  int get contentVersion;
  DateTime? get syncedAt;

  /// Create a copy of SyncResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SyncResultCopyWith<SyncResult> get copyWith =>
      _$SyncResultCopyWithImpl<SyncResult>(this as SyncResult, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SyncResult &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.categoriesUpserted, categoriesUpserted) ||
                other.categoriesUpserted == categoriesUpserted) &&
            (identical(other.wordsUpserted, wordsUpserted) ||
                other.wordsUpserted == wordsUpserted) &&
            (identical(other.wordsUnpublished, wordsUnpublished) ||
                other.wordsUnpublished == wordsUnpublished) &&
            (identical(other.contentVersion, contentVersion) ||
                other.contentVersion == contentVersion) &&
            (identical(other.syncedAt, syncedAt) ||
                other.syncedAt == syncedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      message,
      categoriesUpserted,
      wordsUpserted,
      wordsUnpublished,
      contentVersion,
      syncedAt);

  @override
  String toString() {
    return 'SyncResult(status: $status, message: $message, categoriesUpserted: $categoriesUpserted, wordsUpserted: $wordsUpserted, wordsUnpublished: $wordsUnpublished, contentVersion: $contentVersion, syncedAt: $syncedAt)';
  }
}

/// @nodoc
abstract mixin class $SyncResultCopyWith<$Res> {
  factory $SyncResultCopyWith(
          SyncResult value, $Res Function(SyncResult) _then) =
      _$SyncResultCopyWithImpl;
  @useResult
  $Res call(
      {SyncStatus status,
      String message,
      int categoriesUpserted,
      int wordsUpserted,
      int wordsUnpublished,
      int contentVersion,
      DateTime? syncedAt});
}

/// @nodoc
class _$SyncResultCopyWithImpl<$Res> implements $SyncResultCopyWith<$Res> {
  _$SyncResultCopyWithImpl(this._self, this._then);

  final SyncResult _self;
  final $Res Function(SyncResult) _then;

  /// Create a copy of SyncResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? message = null,
    Object? categoriesUpserted = null,
    Object? wordsUpserted = null,
    Object? wordsUnpublished = null,
    Object? contentVersion = null,
    Object? syncedAt = freezed,
  }) {
    return _then(_self.copyWith(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as SyncStatus,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      categoriesUpserted: null == categoriesUpserted
          ? _self.categoriesUpserted
          : categoriesUpserted // ignore: cast_nullable_to_non_nullable
              as int,
      wordsUpserted: null == wordsUpserted
          ? _self.wordsUpserted
          : wordsUpserted // ignore: cast_nullable_to_non_nullable
              as int,
      wordsUnpublished: null == wordsUnpublished
          ? _self.wordsUnpublished
          : wordsUnpublished // ignore: cast_nullable_to_non_nullable
              as int,
      contentVersion: null == contentVersion
          ? _self.contentVersion
          : contentVersion // ignore: cast_nullable_to_non_nullable
              as int,
      syncedAt: freezed == syncedAt
          ? _self.syncedAt
          : syncedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// Adds pattern-matching-related methods to [SyncResult].
extension SyncResultPatterns on SyncResult {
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
    TResult Function(_SyncResult value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SyncResult() when $default != null:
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
    TResult Function(_SyncResult value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SyncResult():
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
    TResult? Function(_SyncResult value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SyncResult() when $default != null:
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
            SyncStatus status,
            String message,
            int categoriesUpserted,
            int wordsUpserted,
            int wordsUnpublished,
            int contentVersion,
            DateTime? syncedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SyncResult() when $default != null:
        return $default(
            _that.status,
            _that.message,
            _that.categoriesUpserted,
            _that.wordsUpserted,
            _that.wordsUnpublished,
            _that.contentVersion,
            _that.syncedAt);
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
            SyncStatus status,
            String message,
            int categoriesUpserted,
            int wordsUpserted,
            int wordsUnpublished,
            int contentVersion,
            DateTime? syncedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SyncResult():
        return $default(
            _that.status,
            _that.message,
            _that.categoriesUpserted,
            _that.wordsUpserted,
            _that.wordsUnpublished,
            _that.contentVersion,
            _that.syncedAt);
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
            SyncStatus status,
            String message,
            int categoriesUpserted,
            int wordsUpserted,
            int wordsUnpublished,
            int contentVersion,
            DateTime? syncedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SyncResult() when $default != null:
        return $default(
            _that.status,
            _that.message,
            _that.categoriesUpserted,
            _that.wordsUpserted,
            _that.wordsUnpublished,
            _that.contentVersion,
            _that.syncedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _SyncResult implements SyncResult {
  const _SyncResult(
      {required this.status,
      required this.message,
      this.categoriesUpserted = 0,
      this.wordsUpserted = 0,
      this.wordsUnpublished = 0,
      this.contentVersion = 0,
      this.syncedAt});

  @override
  final SyncStatus status;
  @override
  final String message;
  @override
  @JsonKey()
  final int categoriesUpserted;
  @override
  @JsonKey()
  final int wordsUpserted;
  @override
  @JsonKey()
  final int wordsUnpublished;
  @override
  @JsonKey()
  final int contentVersion;
  @override
  final DateTime? syncedAt;

  /// Create a copy of SyncResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SyncResultCopyWith<_SyncResult> get copyWith =>
      __$SyncResultCopyWithImpl<_SyncResult>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SyncResult &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.categoriesUpserted, categoriesUpserted) ||
                other.categoriesUpserted == categoriesUpserted) &&
            (identical(other.wordsUpserted, wordsUpserted) ||
                other.wordsUpserted == wordsUpserted) &&
            (identical(other.wordsUnpublished, wordsUnpublished) ||
                other.wordsUnpublished == wordsUnpublished) &&
            (identical(other.contentVersion, contentVersion) ||
                other.contentVersion == contentVersion) &&
            (identical(other.syncedAt, syncedAt) ||
                other.syncedAt == syncedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      message,
      categoriesUpserted,
      wordsUpserted,
      wordsUnpublished,
      contentVersion,
      syncedAt);

  @override
  String toString() {
    return 'SyncResult(status: $status, message: $message, categoriesUpserted: $categoriesUpserted, wordsUpserted: $wordsUpserted, wordsUnpublished: $wordsUnpublished, contentVersion: $contentVersion, syncedAt: $syncedAt)';
  }
}

/// @nodoc
abstract mixin class _$SyncResultCopyWith<$Res>
    implements $SyncResultCopyWith<$Res> {
  factory _$SyncResultCopyWith(
          _SyncResult value, $Res Function(_SyncResult) _then) =
      __$SyncResultCopyWithImpl;
  @override
  @useResult
  $Res call(
      {SyncStatus status,
      String message,
      int categoriesUpserted,
      int wordsUpserted,
      int wordsUnpublished,
      int contentVersion,
      DateTime? syncedAt});
}

/// @nodoc
class __$SyncResultCopyWithImpl<$Res> implements _$SyncResultCopyWith<$Res> {
  __$SyncResultCopyWithImpl(this._self, this._then);

  final _SyncResult _self;
  final $Res Function(_SyncResult) _then;

  /// Create a copy of SyncResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? status = null,
    Object? message = null,
    Object? categoriesUpserted = null,
    Object? wordsUpserted = null,
    Object? wordsUnpublished = null,
    Object? contentVersion = null,
    Object? syncedAt = freezed,
  }) {
    return _then(_SyncResult(
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as SyncStatus,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      categoriesUpserted: null == categoriesUpserted
          ? _self.categoriesUpserted
          : categoriesUpserted // ignore: cast_nullable_to_non_nullable
              as int,
      wordsUpserted: null == wordsUpserted
          ? _self.wordsUpserted
          : wordsUpserted // ignore: cast_nullable_to_non_nullable
              as int,
      wordsUnpublished: null == wordsUnpublished
          ? _self.wordsUnpublished
          : wordsUnpublished // ignore: cast_nullable_to_non_nullable
              as int,
      contentVersion: null == contentVersion
          ? _self.contentVersion
          : contentVersion // ignore: cast_nullable_to_non_nullable
              as int,
      syncedAt: freezed == syncedAt
          ? _self.syncedAt
          : syncedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

// dart format on
