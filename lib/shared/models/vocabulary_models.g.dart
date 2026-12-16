// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    _CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      wordCount: (json['wordCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$CategoryModelToJson(_CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'sortOrder': instance.sortOrder,
      'wordCount': instance.wordCount,
    };

_WordExampleModel _$WordExampleModelFromJson(Map<String, dynamic> json) =>
    _WordExampleModel(
      id: json['id'] as String,
      sentence: json['sentence'] as String,
      explanation: json['explanation'] as String? ?? '',
    );

Map<String, dynamic> _$WordExampleModelToJson(_WordExampleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sentence': instance.sentence,
      'explanation': instance.explanation,
    };

_WordPhraseModel _$WordPhraseModelFromJson(Map<String, dynamic> json) =>
    _WordPhraseModel(
      id: json['id'] as String,
      phrase: json['phrase'] as String,
      meaning: json['meaning'] as String? ?? '',
      example: json['example'] as String? ?? '',
    );

Map<String, dynamic> _$WordPhraseModelToJson(_WordPhraseModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phrase': instance.phrase,
      'meaning': instance.meaning,
      'example': instance.example,
    };
