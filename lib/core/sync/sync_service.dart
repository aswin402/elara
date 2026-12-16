import 'package:drift/drift.dart';

import '../../app/constants/app_constants.dart';
import '../../shared/models/sync_models.dart';
import '../database/app_database.dart';
import '../errors/app_exception.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import 'content_sync.dart';

/// Orchestrates offline-safe, versioned, incremental vocabulary synchronization.
class SyncService {
  SyncService({
    required AppDatabase db,
    required RemoteContentClient remoteClient,
    required NetworkInfo networkInfo,
    DateTime Function()? clock,
  })  : _db = db,
        _remoteClient = remoteClient,
        _networkInfo = networkInfo,
        _applier = ContentSyncApplier(db),
        _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final RemoteContentClient _remoteClient;
  final NetworkInfo _networkInfo;
  final ContentSyncApplier _applier;
  final DateTime Function() _clock;

  bool _isRunning = false;

  Future<AppMetadataData?> getMetadata() async {
    return (_db.select(_db.appMetadata)
          ..where((t) => t.id.equals(AppConstants.metadataSingletonId)))
        .getSingleOrNull();
  }

  Future<SyncResult> syncContent() async {
    // Acquire re-entrancy guard synchronously before any await to avoid TOCTOU races.
    if (_isRunning) {
      return const SyncResult(
        status: SyncStatus.syncing,
        message: 'Synchronization is already in progress.',
      );
    }
    _isRunning = true;

    AppMetadataData? metadata;
    var localVersion = 0;

    try {
      metadata = await getMetadata();
      localVersion = metadata?.contentVersion ?? 0;

      if (!_remoteClient.isConfigured) {
        return SyncResult(
          status: SyncStatus.unconfigured,
          message: 'Using bundled offline library (v$localVersion).',
          contentVersion: localVersion,
          syncedAt: metadata?.lastSyncAt,
        );
      }

      final connected = await _networkInfo.isConnected;
      if (!connected) {
        return SyncResult(
          status: SyncStatus.offline,
          message: 'Offline mode active. All learning features remain available.',
          contentVersion: localVersion,
          syncedAt: metadata?.lastSyncAt,
        );
      }

      final remoteMeta = await _remoteClient.fetchContentMetadata();
      if (remoteMeta.minSchemaVersion > AppConstants.databaseSchemaVersion) {
        return SyncResult(
          status: SyncStatus.error,
          message:
              'A newer app version is needed for the latest vocabulary pack.',
          contentVersion: localVersion,
          syncedAt: metadata?.lastSyncAt,
        );
      }

      if (remoteMeta.contentVersion <= localVersion) {
        final checkedAt = _clock().toUtc();
        await _recordLastChecked(
          localVersion: localVersion,
          checkedAt: checkedAt,
        );
        return SyncResult(
          status: SyncStatus.upToDate,
          message: 'Your vocabulary library is up to date.',
          contentVersion: localVersion,
          syncedAt: checkedAt,
        );
      }

      final updatedSince = metadata?.lastSyncAt;
      final categories =
          await _remoteClient.fetchCategories(updatedSince: updatedSince);
      final words = await _remoteClient.fetchWords(updatedSince: updatedSince);

      // Anchor watermark strictly on server-side timestamps so device clock skew
      // or mid-fetch server writes can never cause permanently skipped rows.
      final watermark = _resolveServerWatermark(
        remoteMeta: remoteMeta,
        categories: categories,
        words: words,
      );

      final applied = await _applier.applyIncrementalUpdate(
        categories: categories,
        words: words,
        targetVersion: remoteMeta.contentVersion,
        syncedAt: watermark,
      );

      final updatedCount = applied.wordsUpserted;
      final summary = updatedCount > 0
          ? 'Added or updated $updatedCount ${updatedCount == 1 ? 'word' : 'words'}.'
          : 'Vocabulary catalog refreshed to v${remoteMeta.contentVersion}.';

      return SyncResult(
        status: SyncStatus.updated,
        message: summary,
        categoriesUpserted: applied.categoriesUpserted,
        wordsUpserted: applied.wordsUpserted,
        wordsUnpublished: applied.wordsUnpublished,
        contentVersion: remoteMeta.contentVersion,
        syncedAt: watermark,
      );
    } on AppException catch (e) {
      return SyncResult(
        status: SyncStatus.error,
        message: e.message,
        contentVersion: localVersion,
        syncedAt: metadata?.lastSyncAt,
      );
    } catch (_) {
      return SyncResult(
        status: SyncStatus.error,
        message: 'Sync could not finish. Local vocabulary remains intact.',
        contentVersion: localVersion,
        syncedAt: metadata?.lastSyncAt,
      );
    } finally {
      _isRunning = false;
    }
  }

  DateTime _resolveServerWatermark({
    required RemoteContentMetadata remoteMeta,
    required List<RemoteCategoryDto> categories,
    required List<RemoteWordDto> words,
  }) {
    var latest = remoteMeta.updatedAt.toUtc();
    for (final cat in categories) {
      final ts = cat.updatedAt?.toUtc();
      if (ts != null && ts.isAfter(latest)) latest = ts;
    }
    for (final word in words) {
      final ts = word.updatedAt?.toUtc();
      if (ts != null && ts.isAfter(latest)) latest = ts;
    }
    return latest;
  }

  Future<void> _recordLastChecked({
    required int localVersion,
    required DateTime checkedAt,
  }) async {
    await _db.into(_db.appMetadata).insertOnConflictUpdate(
          AppMetadataCompanion.insert(
            id: const Value(AppConstants.metadataSingletonId),
            contentVersion: Value(localVersion),
            lastSyncAt: Value(checkedAt),
            schemaVersion: const Value(AppConstants.databaseSchemaVersion),
          ),
        );
  }
}
