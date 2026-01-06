import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/history_item.dart';

class DatabaseService {
  static late Database _database;
  static bool _isInitialized = false;

  static Future<void> init() async {
    try {
      final databasePath = await getDatabasesPath();
      final path = join(databasePath, 'signify.db');
      
      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
      );
      
      _isInitialized = true;
      print('✅ Database initialized successfully');
    } catch (e) {
      print('❌ Database initialization error: $e');
      _isInitialized = false;
    }
  }

  static Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        letter TEXT NOT NULL,
        confidence REAL NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');
  }

  static Future<void> saveHistory(String letter, double confidence) async {
    if (!_isInitialized) return;
    
    try {
      await _database.insert('history', {
        'letter': letter,
        'confidence': confidence,
        'timestamp': DateTime.now().toIso8601String(),
      });
      print('💾 Saved to history: $letter (${(confidence * 100).toStringAsFixed(1)}%)');
    } catch (e) {
      print('❌ Save history error: $e');
    }
  }

  static Future<List<HistoryItem>> getHistory() async {
    if (!_isInitialized) return [];
    
    try {
      final List<Map<String, dynamic>> maps = await _database.query(
        'history',
        orderBy: 'timestamp DESC',
      );
      
      return List.generate(maps.length, (i) {
        return HistoryItem(
          letter: maps[i]['letter'],
          confidence: maps[i]['confidence'],
          timestamp: DateTime.parse(maps[i]['timestamp']),
        );
      });
    } catch (e) {
      print('❌ Get history error: $e');
      return [];
    }
  }

  static Future<void> clearHistory() async {
    if (!_isInitialized) return;
    
    try {
      await _database.delete('history');
      print('🗑️ History cleared');
    } catch (e) {
      print('❌ Clear history error: $e');
    }
  }

  static Future<void> close() async {
    if (_isInitialized) {
      await _database.close();
      _isInitialized = false;
    }
  }
}