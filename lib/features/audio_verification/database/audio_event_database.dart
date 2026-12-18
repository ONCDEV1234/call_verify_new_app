import 'package:sqflite/sqflite.dart';
import '../models/audio_verification_model.dart';

class AudioEventDatabase {
  AudioEventDatabase._();
  static final instance = AudioEventDatabase._();
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase('$dir/audio_verification_events.db', version: 1,
      onCreate: (database, version) async {
        await database.execute('CREATE TABLE playback_events (id INTEGER PRIMARY KEY AUTOINCREMENT, response_id INTEGER NOT NULL, audio_file_url TEXT NOT NULL, event_type TEXT NOT NULL, position_seconds REAL NOT NULL, event_at TEXT NOT NULL, synced INTEGER NOT NULL DEFAULT 0)');
        await database.execute('CREATE INDEX idx_playback_pending ON playback_events(synced,id)');
      });
    return _db!;
  }

  Future<int> insert(AudioPlaybackEvent event) async =>
      (await db).insert('playback_events', {...event.toJson(), 'synced': 0});

  Future<List<Map<String,dynamic>>> pending({int limit=100}) async =>
      (await db).query('playback_events', where:'synced = 0', orderBy:'id ASC', limit:limit);

  Future<void> markSynced(int id) async =>
      (await db).update('playback_events', {'synced':1}, where:'id = ?', whereArgs:[id]);

  Future<int> pendingCount() async {
    final rows = await (await db).rawQuery('SELECT COUNT(*) AS count FROM playback_events WHERE synced = 0');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<bool> hasPendingFor({required int responseId, required String url}) async {
    final rows = await (await db).query('playback_events', columns:['id'],
      where:'synced = 0 AND response_id = ? AND audio_file_url = ?',
      whereArgs:[responseId,url], limit:1);
    return rows.isNotEmpty;
  }
}
