// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RemoteContentMetadata _$RemoteContentMetadataFromJson(
        Map<String, dynamic> json) =>
    _RemoteContentMetadata(
      contentVersion: (json['content_version'] as num).toInt(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      minSchemaVersion: (json['min_schema_version'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$RemoteContentMetadataToJson(
        _RemoteContentMetadata instance) =>
    <String, dynamic>{
      'content_version': instance.contentVersion,
      'updated_at': instance.updatedAt.toIso8601String(),
      'min_schema_version': instance.minSchemaVersion,
    };

_RemoteCategoryDto _$RemoteCategoryDtoFromJson(Map<String, dynamic> json) =>
    _RemoteCategoryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
    );

Map<String, dynamic> _$RemoteCategoryDtoToJson(_RemoteCategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'sort_order': instance.sortOrder,
      'updated_at': instance.updatedAt?.toIso8601String(),
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };

_RemoteExampleDto _$RemoteExampleDtoFromJson(Map<String, dynamic> json) =>
    _RemoteExampleDto(
      id: json['id'] as String,
      sentence: json['sentence'] as String,
      explanation: json['explanation'] as String? ?? '',
    );

Map<String, dynamic> _$RemoteExampleDtoToJson(_RemoteExampleDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sentence': instance.sentence,
      'explanation': instance.explanation,
    };

_RemotePhraseDto _$RemotePhraseDtoFromJson(Map<String, dynamic> json) =>
    _RemotePhraseDto(
      id: json['id'] as String,
      phrase: json['phrase'] as String,
      meaning: json['meaning'] as String? ?? '',
      example: json['example'] as String? ?? '',
    );

Map<String, dynamic> _$RemotePhraseDtoToJson(_RemotePhraseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phrase': instance.phrase,
      'meaning': instance.meaning,
      'example': instance.example,
    };

_RemoteWordDto _$RemoteWordDtoFromJson(Map<String, dynamic> json) =>
    _RemoteWordDto(
      id: json['id'] as String,
      word: json['word'] as String,
      pronunciation: json['pronunciation'] as String? ?? '',
      phonetic: json['phonetic'] as String? ?? '',
      partOfSpeech: json['part_of_speech'] as String? ?? '',
      definition: json['definition'] as String,
      detailedMeaning: json['detailed_meaning'] as String? ?? '',
      usage: json['usage'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'intermediate',
      categoryId: json['category_id'] as String,
      audioUrl: json['audio_url'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      published: json['published'] as bool? ?? true,
      deletedAt: json['deleted_at'] == null
          ? null
          : DateTime.parse(json['deleted_at'] as String),
      synonyms: (json['synonyms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      antonyms: (json['antonyms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      examples: (json['examples'] as List<dynamic>?)
              ?.map((e) => RemoteExampleDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      phrases: (json['phrases'] as List<dynamic>?)
              ?.map((e) => RemotePhraseDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$RemoteWordDtoToJson(_RemoteWordDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'word': instance.word,
      'pronunciation': instance.pronunciation,
      'phonetic': instance.phonetic,
      'part_of_speech': instance.partOfSpeech,
      'definition': instance.definition,
      'detailed_meaning': instance.detailedMeaning,
      'usage': instance.usage,
      'difficulty': instance.difficulty,
      'category_id': instance.categoryId,
      'audio_url': instance.audioUrl,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'published': instance.published,
      'deleted_at': instance.deletedAt?.toIso8601String(),
      'synonyms': instance.synonyms,
      'antonyms': instance.antonyms,
      'examples': instance.examples,
      'phrases': instance.phrases,
    };
