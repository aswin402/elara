import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/models/sync_models.dart';
import '../shared/providers/app_providers.dart';
import 'constants/app_constants.dart';
import 'router.dart';

/// Root ELARA application widget.
class ElaraApp extends ConsumerStatefulWidget {
  const ElaraApp({super.key, this.enableBackgroundSync = true});

  final bool enableBackgroundSync;

  @override
  ConsumerState<ElaraApp> createState() => _ElaraAppState();
}

class _ElaraAppState extends ConsumerState<ElaraApp>
    with WidgetsBindingObserver {
  StreamSubscription<bool>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.enableBackgroundSync) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_runQuietBackgroundSync());
        _connectivitySub = ref
            .read(networkInfoProvider)
            .onConnectivityChanged
            .listen((connected) {
          if (connected && mounted) {
            unawaited(_runQuietBackgroundSync());
          }
        });
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.enableBackgroundSync) {
      unawaited(_runQuietBackgroundSync());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_connectivitySub?.cancel());
    super.dispose();
  }

  /// Checks for remote content updates silently after local UI is already live.
  Future<void> _runQuietBackgroundSync() async {
    try {
      final result = await ref.read(syncServiceProvider).syncContent();
      if (!mounted) return;
      ref.read(lastSyncResultProvider.notifier).state = result;
      if (result.status == SyncStatus.updated) {
        bumpDataRefresh(ref);
      }
    } catch (_) {
      // Never disturb the offline-first reading experience on background sync errors.
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final lightTheme = ref.watch(lightThemeProvider);
    final darkTheme = ref.watch(darkThemeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
