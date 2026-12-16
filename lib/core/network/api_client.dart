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
  })  : _baseUrl = (baseUrl ?? AppConstants.supabaseUrl).trim(),
        _anonKey = (anonKey ?? AppConstants.supabaseAnonKey).trim(),
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;
  final String _baseUrl;
  final String _anonKey;
  final int maxRetries;

  @override
  bool get isConfigured => _baseUrl.isNotEmpty && _anonKey.isNotEmpty;

  Map<String, String> get _headers => {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Accept': 'application/json',
      };

  String _endpoint(String path) {
    final trimmed = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    return '$trimmed/rest/v1/$path';
  }

  @override
  Future<RemoteContentMetadata> fetchContentMetadata() async {
    _ensureConfigured();
    final data = await _getWithRetry<List<dynamic>>(
      _endpoint('content_metadata'),
      queryParameters: {
        'select': 'content_version,updated_at,min_schema_version',
        'id': 'eq.1',
        'limit': 1,
      },
    );
    if (data.isEmpty || data.first is! Map<String, dynamic>) {
      throw const SyncException('Remote content metadata is missing.');
    }
    return RemoteContentMetadata.fromJson(data.first as Map<String, dynamic>);
  }

  @override
  Future<List<RemoteCategoryDto>> fetchCategories({
    DateTime? updatedSince,
  }) async {
    _ensureConfigured();
    final params = <String, dynamic>{
      'select': 'id,name,description,sort_order,updated_at,deleted_at',
      'order': 'sort_order.asc',
    };
    if (updatedSince != null) {
      params['updated_at'] = 'gt.${updatedSince.toUtc().toIso8601String()}';
    }
    final data = await _getWithRetry<List<dynamic>>(
      _endpoint('categories'),
      queryParameters: params,
    );
    return data
        .whereType<Map<String, dynamic>>()
        .map(RemoteCategoryDto.fromJson)
        .toList();
  }

  @override
  Future<List<RemoteWordDto>> fetchWords({DateTime? updatedSince}) async {
    _ensureConfigured();
    final params = <String, dynamic>{
      'select':
          'id,word,pronunciation,phonetic,part_of_speech,definition,detailed_meaning,usage,difficulty,category_id,audio_url,created_at,updated_at,published,deleted_at,synonyms(synonym),antonyms(antonym),examples(id,sentence,explanation),phrases(id,phrase,meaning,example)',
      'order': 'updated_at.asc',
    };
    if (updatedSince != null) {
      params['updated_at'] = 'gt.${updatedSince.toUtc().toIso8601String()}';
    }
    final data = await _getWithRetry<List<dynamic>>(
      _endpoint('words'),
      queryParameters: params,
    );

    return data.whereType<Map<String, dynamic>>().map((raw) {
      final normalized = Map<String, dynamic>.from(raw);
      normalized['synonyms'] = _flattenTextList(raw['synonyms'], 'synonym');
      normalized['antonyms'] = _flattenTextList(raw['antonyms'], 'antonym');
      return RemoteWordDto.fromJson(normalized);
    }).toList();
  }

  List<String> _flattenTextList(dynamic raw, String field) {
    if (raw is! List) return const [];
    return raw
        .map((item) {
          if (item is String) return item;
          if (item is Map<String, dynamic>) {
            return (item[field] ?? '').toString();
          }
          return '';
        })
        .where((v) => v.trim().isNotEmpty)
        .toList();
  }

  void _ensureConfigured() {
    if (!isConfigured) {
      throw const NetworkException('Remote content endpoint is not configured.');
    }
  }

  Future<T> _getWithRetry<T>(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    Object? lastError;
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      try {
        final response = await _dio.get<T>(
          url,
          queryParameters: queryParameters,
          options: Options(headers: _headers),
        );
        final body = response.data;
        if (body == null) {
          throw const NetworkException('Empty response from content server.');
        }
        return body;
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        final isRetryable = status == 0 || status >= 500 || status == 429;
        if (!isRetryable || attempt == maxRetries - 1) {
          throw NetworkException(
            'Content request failed (${e.message ?? status}).',
            e,
          );
        }
        await Future<void>.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      }
    }
    throw NetworkException('Content request failed after retries.', lastError);
  }
}
