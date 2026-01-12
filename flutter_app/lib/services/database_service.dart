import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('edge_sight.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Chat History Table
    await db.execute('''
      CREATE TABLE chat_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        message TEXT NOT NULL,
        response TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');

    // Diary Table
    await db.execute('''
      CREATE TABLE diary (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        title TEXT,
        content TEXT NOT NULL,
        date TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');

    // Emotion Log Table
    await db.execute('''
      CREATE TABLE emotion_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        emotion TEXT NOT NULL,
        context TEXT,
        response TEXT,
        timestamp INTEGER NOT NULL
      )
    ''');

    // Medical Reminders Table
    await db.execute('''
      CREATE TABLE medical_reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        medicine_name TEXT NOT NULL,
        dosage TEXT,
        frequency TEXT NOT NULL,
        time TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Parental Control Settings Table
    await db.execute('''
      CREATE TABLE parental_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        time_limit INTEGER NOT NULL,
        restricted_topics TEXT,
        pin TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // User Settings Table
    await db.execute('''
      CREATE TABLE user_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL UNIQUE,
        speech_speed REAL NOT NULL DEFAULT 1.0,
        volume REAL NOT NULL DEFAULT 1.0,
        voice_type TEXT NOT NULL DEFAULT 'default'
      )
    ''');
  }

  // Chat History Methods
  Future<void> saveChatMessage(String userId, String message, String response) async {
    final db = await database;
    await db.insert('chat_history', {
      'user_id': userId,
      'message': message,
      'response': response,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getChatHistory(String userId, {int limit = 50}) async {
    final db = await database;
    return await db.query(
      'chat_history',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }

  // Diary Methods
  Future<void> saveDiary(String userId, String content, {String? title}) async {
    final db = await database;
    await db.insert('diary', {
      'user_id': userId,
      'title': title ?? 'Diary Entry',
      'content': content,
      'date': DateTime.now().toIso8601String().split('T')[0],
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<Map<String, dynamic>?> getDiaryByDate(String userId, String date) async {
    final db = await database;
    final results = await db.query(
      'diary',
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, date],
      orderBy: 'timestamp DESC',
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllDiaries(String userId) async {
    final db = await database;
    return await db.query(
      'diary',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
    );
  }

  // Emotion Log Methods
  Future<void> saveEmotionLog(String userId, String emotion, String context, String response) async {
    final db = await database;
    await db.insert('emotion_log', {
      'user_id': userId,
      'emotion': emotion,
      'context': context,
      'response': response,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getEmotionLogs(String userId, {int limit = 20}) async {
    final db = await database;
    return await db.query(
      'emotion_log',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }

  // Medical Reminders Methods
  Future<void> addMedicalReminder(
    String userId,
    String medicineName,
    String frequency,
    String time, {
    String? dosage,
    String? endDate,
  }) async {
    final db = await database;
    await db.insert('medical_reminders', {
      'user_id': userId,
      'medicine_name': medicineName,
      'dosage': dosage,
      'frequency': frequency,
      'time': time,
      'start_date': DateTime.now().toIso8601String().split('T')[0],
      'end_date': endDate,
      'active': 1,
    });
  }

  Future<List<Map<String, dynamic>>> getActiveReminders(String userId) async {
    final db = await database;
    return await db.query(
      'medical_reminders',
      where: 'user_id = ? AND active = 1',
      whereArgs: [userId],
      orderBy: 'time ASC',
    );
  }

  Future<void> deactivateReminder(int id) async {
    final db = await database;
    await db.update(
      'medical_reminders',
      {'active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Parental Control Methods
  Future<void> saveParentalSettings(
    String userId,
    int timeLimit,
    String pin, {
    String? restrictedTopics,
  }) async {
    final db = await database;
    await db.insert(
      'parental_settings',
      {
        'user_id': userId,
        'time_limit': timeLimit,
        'restricted_topics': restrictedTopics ?? '',
        'pin': pin,
        'enabled': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getParentalSettings(String userId) async {
    final db = await database;
    final results = await db.query(
      'parental_settings',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<bool> verifyParentalPin(String userId, String pin) async {
    final settings = await getParentalSettings(userId);
    return settings != null && settings['pin'] == pin;
  }

  // User Settings Methods
  Future<void> saveUserSettings(
    String userId, {
    double? speechSpeed,
    double? volume,
    String? voiceType,
  }) async {
    final db = await database;
    final existing = await getUserSettings(userId);
    
    if (existing == null) {
      await db.insert('user_settings', {
        'user_id': userId,
        'speech_speed': speechSpeed ?? 1.0,
        'volume': volume ?? 1.0,
        'voice_type': voiceType ?? 'default',
      });
    } else {
      await db.update(
        'user_settings',
        {
          'speech_speed': speechSpeed ?? existing['speech_speed'],
          'volume': volume ?? existing['volume'],
          'voice_type': voiceType ?? existing['voice_type'],
        },
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    }
  }

  Future<Map<String, dynamic>?> getUserSettings(String userId) async {
    final db = await database;
    final results = await db.query(
      'user_settings',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
