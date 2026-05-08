import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/note.dart';

/// DatabaseHelper class quản lý kết nối và thao tác với SQLite database
/// 
/// Sử dụng Singleton pattern để đảm bảo chỉ có một instance duy nhất
/// của database connection trong suốt vòng đời ứng dụng.
/// 
/// Database file: notes.db
/// Table: notes (id, title, content, timestamp)
class DatabaseHelper {
  // Singleton pattern: private constructor và static instance
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  
  // Database instance được khởi tạo lazy (chỉ khi cần thiết)
  static Database? _database;

  /// Getter để lấy database instance với lazy initialization
  /// 
  /// Nếu database chưa được khởi tạo, sẽ gọi _initDatabase() để tạo mới
  /// Returns: Database instance đã được khởi tạo
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Khởi tạo database file và tạo tables
  /// 
  /// Sử dụng path_provider để lấy đúng đường dẫn thư mục database
  /// trên các nền tảng khác nhau (Android, iOS)
  /// 
  /// Trong môi trường test, sử dụng in-memory database
  /// 
  /// Database file name: "notes.db"
  /// Returns: Database instance đã được khởi tạo
  Future<Database> _initDatabase() async {
    try {
      // Trong môi trường test, sử dụng in-memory database
      if (kDebugMode && databaseFactory.toString().contains('ffi')) {
        return await openDatabase(
          inMemoryDatabasePath,
          version: 1,
          onCreate: _createTables,
        );
      }
      
      // Lấy đường dẫn thư mục documents của ứng dụng
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, 'notes.db');
      
      // Mở database, tạo mới nếu chưa tồn tại
      return await openDatabase(
        path,
        version: 1,
        onCreate: _createTables,
      );
    } catch (e) {
      debugPrint('Error initializing database: $e');
      rethrow;
    }
  }

  /// Tạo các tables trong database
  /// 
  /// Được gọi tự động khi database được tạo lần đầu tiên
  /// 
  /// Table schema:
  /// - id: INTEGER PRIMARY KEY AUTOINCREMENT (mã định danh duy nhất)
  /// - title: TEXT NOT NULL (tiêu đề ghi chú)
  /// - content: TEXT NOT NULL (nội dung ghi chú)
  /// - timestamp: TEXT NOT NULL (thời gian tạo/cập nhật, format ISO 8601)
  Future<void> _createTables(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          timestamp TEXT NOT NULL
        )
      ''');
    } catch (e) {
      debugPrint('Error creating tables: $e');
      rethrow;
    }
  }

  /// Thêm một ghi chú mới vào database
  /// 
  /// [note] - Note object cần insert (id có thể null, sẽ được auto-generate)
  /// Returns: id của ghi chú vừa được tạo, hoặc -1 nếu có lỗi
  Future<int> insertNote(Note note) async {
    try {
      final db = await database;
      return await db.insert('notes', note.toMap());
    } catch (e) {
      debugPrint('Error inserting note: $e');
      return -1;
    }
  }

  /// Lấy tất cả ghi chú từ database
  /// 
  /// Ghi chú được sắp xếp theo timestamp giảm dần (mới nhất trước)
  /// Returns: List các Note objects, hoặc empty list nếu không có ghi chú
  Future<List<Note>> getAllNotes() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'notes',
        orderBy: 'timestamp DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Note.fromMap(maps[i]);
      });
    } catch (e) {
      debugPrint('Error getting all notes: $e');
      return [];
    }
  }

  /// Lấy một ghi chú theo id
  /// 
  /// [id] - id của ghi chú cần tìm
  /// Returns: Note object nếu tìm thấy, null nếu không tồn tại hoặc có lỗi
  Future<Note?> getNoteById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'notes',
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (maps.isEmpty) {
        return null;
      }
      
      return Note.fromMap(maps.first);
    } catch (e) {
      debugPrint('Error getting note by id: $e');
      return null;
    }
  }

  /// Cập nhật một ghi chú đã tồn tại
  /// 
  /// [note] - Note object với dữ liệu mới (phải có id)
  /// Returns: số lượng rows bị ảnh hưởng (1 nếu thành công, 0 nếu thất bại)
  Future<int> updateNote(Note note) async {
    try {
      final db = await database;
      return await db.update(
        'notes',
        note.toMap(),
        where: 'id = ?',
        whereArgs: [note.id],
      );
    } catch (e) {
      debugPrint('Error updating note: $e');
      return 0;
    }
  }

  /// Xóa một ghi chú khỏi database
  /// 
  /// [id] - id của ghi chú cần xóa
  /// Returns: số lượng rows bị ảnh hưởng (1 nếu thành công, 0 nếu thất bại)
  Future<int> deleteNote(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'notes',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      debugPrint('Error deleting note: $e');
      return 0;
    }
  }

  /// Reset database instance (chỉ dùng cho testing)
  /// 
  /// Đóng database hiện tại và reset instance về null
  /// để test tiếp theo có thể tạo database mới
  @visibleForTesting
  Future<void> resetDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
