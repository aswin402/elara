import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_models.freezed.dart';
part 'sync_models.g.dart';

enum SyncStatus {
  idle,
  syncing,
  upToDate,
  updated,
  offline,
  unconfigured,
  error,
}

@freezed
abstract class RemoteContentMetadata with _$RemoteContentMetadata {
  const factory RemoteContentMetadata({
    @JsonKey(name: 'content_version') required int contentVersion,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'min_schema_version') @Default(1) int minSchemaVersion,
  }) = _RemoteContentMetadata;

  factory RemoteContentMetadata.fromJson(Map<String, dynamic> json) =>
      _$RemoteContentMetadataFromJson(json);
}

@freezed
abstract class RemoteCategoryDto with _$RemoteCategoryDto {
  const factory RemoteCategoryDto({
    required String id,
    required String name,
    @Default('') String description,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'deleted_at') DateTime? deletedAt,
  }) = _RemoteCategoryDto;

  factory RemoteCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$RemoteCategoryDtoFromJson(json);
}

@freezed
abstract class RemoteExampleDto with _$RemoteExampleDto {
  const factory RemoteExampleDto({
    required String id,
    required String sentence,
    @Default('') String explanation,
  }) = _RemoteExampleDto;

  factory RemoteExampleDto.fromJson(Map<String, dynamic> json) =>
      _$RemoteExampleDtoFromJson(json);
}

@freezed
abstract class RemotePhraseDto with _$RemotePhraseDto {
  const factory RemotePhraseDto({
    required String id,
    required String phrase,
    @Default('') String meaning,
    @Default('') String example,
  }) = _RemotePhraseDto;

  factory RemotePhraseDto.fromJson(Map<String, dynamic> json) =>
      _$RemotePhraseDtoFromJson(json);
}

@freezed
abstract class RemoteWordDto with _$RemoteWordDto {
  const factory RemoteWordDto({
    required String id,
    required String word,
    @Default('') String pronunciation,
    @Default('') String phonetic,
    @JsonKey(name: 'part_of_speech') @Default('') String partOfSpeech,
    required String definition,
    @JsonKey(name: 'detailed_meaning') @Default('') String detailedMeaning,
    @Default('') String usage,
    @Default('intermediate') String difficulty,
    @JsonKey(name: 'category_id') required String categoryId,
    @JsonKey(name: 'audio_url') String? audioUrl,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @Default(true) bool published,
    @JsonKey(name: 'deleted_at') DateTime? deletedAt,
    @Default([]) List<String> synonyms,
    @Default([]) List<String> antonyms,
    @Default([]) List<RemoteExampleDto> examples,
    @Default([]) List<RemotePhraseDto> phrases,
  }) = _RemoteWordDto;

  factory RemoteWordDto.fromJson(Map<String, dynamic> json) =>
      _$RemoteWordDtoFromJson(json);
}

@freezed
abstract class SyncResult with _$SyncResult {
  const factory SyncResult({
    required SyncStatus status,
    required String message,
    @Default(0) int categoriesUpserted,
    @Default(0) int wordsUpserted,
    @Default(0) int wordsUnpublished,
    @Default(0) int contentVersion,
    DateTime? syncedAt,
  }) = _SyncResult;
}
