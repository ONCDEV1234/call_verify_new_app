import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../../core/network/api_provider.dart';
import '../database/audio_event_database.dart';

class AudioEventSyncService extends GetxService {
  final _database = AudioEventDatabase.instance;
  final pendingCount = 0.obs;
  ApiProvider? _api;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _syncing = false, _closed = false;

  Future<AudioEventSyncService> init() async {
    _api = Get.find<ApiProvider>();
    await refreshCount();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        unawaited(syncPendingEvents());
      }
    });
    unawaited(syncPendingEvents());
    return this;
  }

  Future<void> refreshCount() async {
    pendingCount.value = await _database.pendingCount();
  }

  Future<void> syncPendingEvents() async {
    final api = _api;
    if (_syncing || _closed || api == null || !api.hasToken) {
      await refreshCount();
      return;
    }
    _syncing = true;
    try {
      while (!_closed) {
        final rows = await _database.pending(limit: 50);
        if (rows.isEmpty) break;
        var failed = false;
        for (final row in rows) {
          try {
            await api.post('${ApiProvider.apiPrefix}/audio-verification/events', {
              'response_id': row['response_id'],
              'audio_file_url': row['audio_file_url'],
              'event_type': row['event_type'],
              'position_seconds': (row['position_seconds'] as num).toDouble(),
              'event_at': row['event_at'],
            });
            await _database.markSynced(row['id'] as int);
          } catch (_) {
            failed = true;
            break; // Keep order; retry this event before later events.
          }
        }
        if (failed) break;
      }
    } finally {
      _syncing = false;
      await refreshCount();
    }
  }

  @override
  void onClose() {
    _closed = true;
    _subscription?.cancel();
    super.onClose();
  }
}
