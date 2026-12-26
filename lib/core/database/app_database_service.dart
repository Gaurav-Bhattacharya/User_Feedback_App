import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:user_feedback_app/core/error/exception.dart';


typedef DbRow = Map<String, dynamic>;
typedef DbRows = List<DbRow>;

class AppDatabaseService {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final String dbDir = await getDatabasesPath();
      final String dbPath = p.join(dbDir, 'user_feedback.db');

      return await openDatabase(
        dbPath,
        version: 1,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE owners (
              uid TEXT PRIMARY KEY,
              display_name TEXT NOT NULL,
              email TEXT NOT NULL,
              photo_url TEXT,
              last_login_at TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE feedback_entries (
              id TEXT PRIMARY KEY,
              owner_uid TEXT NOT NULL,
              user_name TEXT NOT NULL,
              user_email TEXT NOT NULL,
              user_contact TEXT NOT NULL,
              issue_title TEXT NOT NULL,
              issue_description TEXT NOT NULL,
              user_device TEXT NOT NULL,
              created_at TEXT NOT NULL,
              FOREIGN KEY (owner_uid) REFERENCES owners(uid)
            )
          ''');

          await db.execute('''
            CREATE TABLE feedback_media (
              id TEXT PRIMARY KEY,
              feedback_id TEXT NOT NULL,
              media_type TEXT NOT NULL,
              file_name TEXT NOT NULL,
              media_store_uri TEXT NOT NULL,
              display_path TEXT NOT NULL,
              FOREIGN KEY (feedback_id) REFERENCES feedback_entries(id) ON DELETE CASCADE
            )
          ''');
        },
      );
    } catch (e) {
      throw LocalDatabaseException('Failed to open local database: $e');
    }
  }

  Future<void> upsertOwner(DbRow owner) async {
    try {
      final Database db = await database;
      await db.rawInsert(
        '''
        INSERT INTO owners (uid, display_name, email, photo_url, last_login_at)
        VALUES (?, ?, ?, ?, ?)
        ON CONFLICT(uid) DO UPDATE SET
          display_name = excluded.display_name,
          email = excluded.email,
          photo_url = excluded.photo_url,
          last_login_at = excluded.last_login_at
        ''',
        [
          owner['uid'],
          owner['display_name'],
          owner['email'],
          owner['photo_url'],
          owner['last_login_at'],
        ],
      );
    } catch (e) {
      throw LocalDatabaseException('Failed to save owner profile: $e');
    }
  }

  Future<void> insertFeedbackWithMedia({
    required DbRow entry,
    required DbRows mediaItems,
  }) async {
    try {
      final Database db = await database;
      await db.transaction((Transaction txn) async {
        await txn.insert(
          'feedback_entries',
          entry,
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
        for (final DbRow media in mediaItems) {
          await txn.insert('feedback_media', media);
        }
      });
    } catch (e) {
      throw LocalDatabaseException('Failed to save feedback entry: $e');
    }
  }

  Future<DbRows> getAllFeedbackJoined() async {
    try {
      final Database db = await database;
      return await db.rawQuery('''
        SELECT
          f.*,
          o.display_name AS owner_display_name,
          o.email AS owner_email
        FROM feedback_entries f
        INNER JOIN owners o ON o.uid = f.owner_uid
        ORDER BY f.created_at DESC
      ''');
    } catch (e) {
      throw LocalDatabaseException('Failed to read feedback entries: $e');
    }
  }

  Future<DbRows> getMediaForFeedback(String feedbackId) async {
    try {
      final Database db = await database;
      return await db.query(
        'feedback_media',
        where: 'feedback_id = ?',
        whereArgs: [feedbackId],
      );
    } catch (e) {
      throw LocalDatabaseException('Failed to read feedback media: $e');
    }
  }

  Future<int> getFeedbackCount() async {
    try {
      final Database db = await database;
      final DbRows result = await db.rawQuery(
        'SELECT COUNT(*) AS count FROM feedback_entries',
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw LocalDatabaseException('Failed to count feedback entries: $e');
    }
  }
}