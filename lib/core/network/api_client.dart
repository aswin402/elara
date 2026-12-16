import 'dart:math';

import 'package:dio/dio.dart';

import '../../app/constants/app_constants.dart';
import '../../shared/models/sync_models.dart';
import '../errors/app_exception.dart';

/// Remote content API contract implemented by Supabase REST client.
abstract interface class RemoteContentClient {
  bool get isConfigured;

  Future<RemoteContentMetadata> fetchContentMetadata();

  Future<List<RemoteCategoryDto>> fetchCategories({DateTime? updatedSince});

  Future<List<RemoteWordDto>> fetchWords({DateTime? updatedSince});

  void close();
}

/// Dio-based read-only Supabase PostgREST client.
///
/// Uses only the public `SUPABASE_ANON_KEY` with PostgreSQL Row Level Security.
/// Never accepts or transmits a service-role key.
class SupabaseApiClient implements RemoteContentClient {
  SupabaseApiClient({
    Dio? dio,
    String? baseUrl,
    String? anonKey,
    this.maxRetries = 3,
    this.pageSize = AppConstants.syncPageSize,
    Random? random,
  })  : _baseUrl = (baseUrl ?? AppConstants.supabaseUrl).trim(),
        _anonKey = (anonKey ?? AppConstants.supabaseAnonKey).trim(),
        _ownsDio = dio == null,
        _random = random ?? Random(),
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;
  final bool _ownsDio;
  final String _baseUrl;
  final String _anonKey;
  final int maxRetries;
  final int pageSize;
  final Random _random;

  @override
  bool get isConfigured => AppConstants.isValidRemoteConfig(_baseUrl, _anonKey);

  Map<String, String> _headers({Map<String, String>? extra}) => {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Accept': 'application/json',
        ...?extra,
      };

  Uri _endpointUri(String resource, [Map<String, dynamic>? queryParameters]) {
    final base = Uri.parse(_baseUrl);
    final baseSegments = base.pathSegments.where((s) => s.isNotEmpty).toList();
    return base.replace(
      pathSegments: [...baseSegments, 'rest', 'v1', resource],
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  @override
  Future<RemoteContentMetadata> fetchContentMetadata() async {
    _ensureConfigured();
    final rows = await _getJsonListWithRetry(
      _endpointUri('content_metadata', {
        'select': 'content_version,updated_at,min_schema_version',
        'id': 'eq.${AppConstants.metadataSingletonId}',
        'limit': 1,
      }),
    );
    if (rows.isEmpty || rows.first is! Map<String, dynamic>) {
      throw const SyncException('Remote content metadata is missing.');
    }
    try {
      return RemoteContentMetadata.fromJson(rows.first as Map<String, dynamic>);
    } catch (e) {
      throw SyncException('Malformed remote content metadata.', e);
    }
  }

  @override
  Future<List<RemoteCategoryDto>> fetchCategories({
    DateTime? updatedSince,
  }) async {
    _ensureConfigured();
    final baseParams = <String, dynamic>{
      'select': 'id,name,description,sort_order,updated_at,deleted_at',
      'order': 'sort_order.asc,id.asc',
    };
    if (updatedSince != null) {
      baseParams['updated_at'] = 'gte.${updatedSince.toUtc().toIso8601String()}';
    }
    final rows = await _fetchAllPages('categories', baseParams);
    try {
      return rows.map(RemoteCategoryDto.fromJson).toList();
    } catch (e) {
      throw SyncException('Malformed remote category payload.', e);
    }
  }

  @override
  Future<List<RemoteWordDto>> fetchWords({DateTime? updatedSince}) async {
    _ensureConfigured();
    final baseParams = <String, dynamic>{
      'select':
          'id,word,pronunciation,phonetic,part_of_speech,definition,detailed_meaning,usage,difficulty,category_id,audio_url,created_at,updated_at,published,deleted_at,synonyms(id,synonym),antonyms(id,antonym),examples(id,sentence,explanation),phrases(id,phrase,meaning,example)',
      'order': 'updated_at.asc,id.asc',
    };
    if (updatedSince != null) {
      baseParams['updated_at'] = 'gte.${updatedSince.toUtc().toIso8601String()}';
    }
    final rows = await _fetchAllPages('words', baseParams);
    try {
      return rows.map(_decodeWordRow).toList();
    } catch (e) {
      throw SyncException('Malformed remote word payload.', e);
    }
  }

  /// Paginates through PostgREST using `Range` headers so catalogs larger than
  /// Supabase's 1,000-row default cap are never silently truncated.
  Future<List<Map<String, dynamic>>> _fetchAllPages(
    String resource,
    Map<String, dynamic> baseParams,
  ) async {
    final safePageSize = pageSize < 1 ? AppConstants.syncPageSize : pageSize;
    final allRows = <Map<String, dynamic>>[];
    var offset = 0;

    while (true) {
      final page = await _getJsonListWithRetry(
        _endpointUri(resource, baseParams),
        extraHeaders: {
          'Range-Unit': 'items',
          'Range': '$offset-${offset + safePageSize - 1}',
        },
      );

      final maps = <Map<String, dynamic>>[];
      for (final entry in page) {
        if (entry is! Map<String, dynamic>) {
          throw const SyncException('Unexpected non-object item in content list.');
        }
        maps.add(entry);
      }

      allRows.addAll(maps);
      if (page.length < safePageSize) {
        break;
      }
      offset += safePageSize;
    }

    return allRows;
  }

  RemoteWordDto _decodeWordRow(Map<String, dynamic> raw) {
    final synonyms = _decodeOrderedRelationTexts(raw['synonyms'], 'synonym');
    final antonyms = _decodeOrderedRelationTexts(raw['antonyms'], 'antonym');
    final examples = _decodeRelationObjects(
      raw['examples'],
      RemoteExampleDto.fromJson,
    );
    final phrases = _decodeRelationObjects(
      raw['phrases'],
      RemotePhraseDto.fromJson,
    );

    return RemoteWordDto(
      id: (raw['id'] as String?) ?? '',
      word: (raw['word'] as String?) ?? '',
      pronunciation: (raw['pronunciation'] as String?) ?? '',
      phonetic: (raw['phonetic'] as String?) ?? '',
      partOfSpeech: (raw['part_of_speech'] as String?) ?? '',
      definition: (raw['definition'] as String?) ?? '',
      detailedMeaning: (raw['detailed_meaning'] as String?) ?? '',
      usage: (raw['usage'] as String?) ?? '',
      difficulty: (raw['difficulty'] as String?) ?? 'intermediate',
      categoryId: (raw['category_id'] as String?) ?? '',
      audioUrl: raw['audio_url'] as String?,
      createdAt: _parseOptionalDateTime(raw['created_at']),
      updatedAt: _parseOptionalDateTime(raw['updated_at']),
      published: (raw['published'] as bool?) ?? true,
      deletedAt: _parseOptionalDateTime(raw['deleted_at']),
      synonyms: synonyms,
      antonyms: antonyms,
      examples: examples,
      phrases: phrases,
    );
  }

  DateTime? _parseOptionalDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.parse(value);
    }
    throw FormatException('Invalid timestamp value: $value');
  }

  List<String> _decodeOrderedRelationTexts(dynamic raw, String valueKey) {
    if (raw == null) return const [];
    if (raw is! List) {
      throw FormatException('Expected list for "$valueKey" relation.');
    }
    final keyed = <(String, String)>[];
    for (var i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is String) {
        final trimmed = item.trim();
        if (trimmed.isNotEmpty) keyed.add(('$i', trimmed));
      } else if (item is Map<String, dynamic>) {
        final id = (item['id'] ?? '$i').toString();
        final text = (item[valueKey] ?? '').toString().trim();
        if (text.isNotEmpty) keyed.add((id, text));
      } else {
        throw FormatException('Unexpected element in "$valueKey" relation.');
      }
    }
    keyed.sort((a, b) => a.$1.compareTo(b.$1));
    return keyed.map((e) => e.$2).toList();
  }

  List<T> _decodeRelationObjects<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) decoder,
  ) {
    if (raw == null) return const [];
    if (raw is! List) {
      throw const FormatException('Expected list for relation objects.');
    }
    final maps = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Expected object in relation list.');
      }
      maps.add(item);
    }
    maps.sort(
      (a, b) => (a['id'] ?? '').toString().compareTo((b['id'] ?? '').toString()),
    );
    return maps.map(decoder).toList();
  }

  void _ensureConfigured() {
    if (!isConfigured) {
      throw const NetworkException('Remote content endpoint is not configured.');
    }
  }

  Future<List<dynamic>> _getJsonListWithRetry(
    Uri uri, {
    Map<String, String>? extraHeaders,
  }) async {
    final attempts = maxRetries < 1 ? 1 : maxRetries;
    Object? lastError;

    for (var attempt = 0; attempt < attempts; attempt++) {
      try {
        final response = await _dio.getUri<dynamic>(
          uri,
          options: Options(headers: _headers(extra: extraHeaders)),
        );
        final body = response.data;
        if (body == null) {
          throw const NetworkException('Empty response from content server.');
        }
        if (body is! List<dynamic>) {
          throw const SyncException(
            'Unexpected response format from content server.',
          );
        }
        return body;
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        final isRetryable = _isRetryableDioError(e, status);
        if (!isRetryable || attempt == attempts - 1) {
          throw NetworkException(
            'Content request failed (${e.message ?? status}).',
            e,
          );
        }
        await Future<void>.delayed(_retryDelay(attempt, e.response?.headers));
      }
    }
    throw NetworkException('Content request failed after retries.', lastError);
  }

  bool _isRetryableDioError(DioException error, int statusCode) {
    if (error.type == DioExceptionType.cancel ||
        error.type == DioExceptionType.badCertificate) {
      return false;
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return true;
    }
    return statusCode == 429 || statusCode >= 500;
  }

  Duration _retryDelay(int attempt, Headers? headers) {
    final retryAfter = headers?.value('retry-after');
    if (retryAfter != null) {
      final seconds = int.tryParse(retryAfter.trim());
      if (seconds != null && seconds > 0) {
        return Duration(seconds: seconds.clamp(1, 30));
      }
    }
    final baseMs = 300 * (1 << attempt);
    final jitterMs = _random.nextInt(150);
    return Duration(milliseconds: baseMs + jitterMs);
  }

  @override
  void close() {
    if (_ownsDio) {
      _dio.close();
    }
  }
}
