import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../database/db_helper.dart';

/// NoteProvider class quản lý trạng thái ứng dụng sử dụng ChangeNotifier pattern
/// 
/// Class này duy trì danh sách ghi chú trong bộ nhớ và điều phối các thao tác
/// CRUD giữa UI và DatabaseHelper. Khi dữ liệu thay đổi, notifyListeners() được
/// gọi để tự động cập nhật UI.
class NoteProvider extends ChangeNotifier {
  /// Danh sách ghi chú trong bộ nhớ (private)
  List<Note> _notes = [];
  
  /// Instance của DatabaseHelper để thực hiện các thao tác database
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Getter trả về danh sách ghi chú dưới dạng unmodifiable list
  /// 
  /// Điều này ngăn chặn việc sửa đổi trực tiếp danh sách từ bên ngoài,
  /// đảm bảo mọi thay đổi phải thông qua các methods của Provider
  /// 
  /// Returns: Unmodifiable view của danh sách ghi chú
  List<Note> get notes => List.unmodifiable(_notes);

  /// Getter trả về số lượng ghi chú hiện có
  /// 
  /// Returns: Số lượng ghi chú trong danh sách
  int get noteCount => _notes.length;

  /// Load tất cả ghi chú từ database vào bộ nhớ
  /// 
  /// Method này được gọi khi khởi tạo ứng dụng hoặc khi cần refresh
  /// danh sách ghi chú từ database. Sau khi load xong, notifyListeners()
  /// được gọi để cập nhật UI.
  Future<void> loadNotes() async {
    _notes = await _dbHelper.getAllNotes();
    notifyListeners();
  }

  /// Tạo một ghi chú mới
  /// 
  /// Method này thực hiện validation, insert vào database, thêm vào danh sách
  /// trong bộ nhớ, và notify listeners để cập nhật UI.
  /// 
  /// Parameters:
  ///   - title: Tiêu đề ghi chú
  ///   - content: Nội dung ghi chú
  /// 
  /// Returns:
  ///   - Map với keys:
  ///     - 'success': bool - true nếu thành công, false nếu thất bại
  ///     - 'error': String? - thông báo lỗi nếu có
  ///     - 'id': int? - id của ghi chú vừa tạo nếu thành công
  Future<Map<String, dynamic>> createNote(String title, String content) async {
    try {
      // Validate title
      final titleError = validateTitle(title);
      if (titleError != null) {
        return {
          'success': false,
          'error': titleError,
        };
      }

      // Validate content
      final contentError = validateContent(content);
      if (contentError != null) {
        return {
          'success': false,
          'error': contentError,
        };
      }

      // Tạo Note object mới với timestamp hiện tại
      final note = Note(
        title: title.trim(),
        content: content.trim(),
        timestamp: DateTime.now(),
      );

      // Insert vào database
      final id = await _dbHelper.insertNote(note);

      // Kiểm tra kết quả insert
      if (id == -1) {
        return {
          'success': false,
          'error': 'Đã xảy ra lỗi khi lưu ghi chú. Vui lòng thử lại.',
        };
      }

      // Thêm note với id vào danh sách trong bộ nhớ
      final noteWithId = note.copyWith(id: id);
      _notes.insert(0, noteWithId); // Thêm vào đầu danh sách (newest first)

      // Notify listeners để cập nhật UI
      notifyListeners();

      return {
        'success': true,
        'id': id,
      };
    } catch (e) {
      debugPrint('Error in createNote: $e');
      return {
        'success': false,
        'error': 'Đã xảy ra lỗi. Vui lòng thử lại.',
      };
    }
  }

  /// Lấy một ghi chú theo id
  /// 
  /// Method này tìm kiếm ghi chú trong danh sách bộ nhớ trước, nếu không tìm thấy
  /// sẽ query từ database.
  /// 
  /// Parameters:
  ///   - id: id của ghi chú cần tìm
  /// 
  /// Returns:
  ///   - Note object nếu tìm thấy
  ///   - null nếu không tìm thấy
  Note? getNoteById(int id) {
    try {
      // Tìm trong danh sách bộ nhớ trước
      return _notes.firstWhere(
        (note) => note.id == id,
        orElse: () => throw StateError('Note not found'),
      );
    } catch (e) {
      // Không tìm thấy trong bộ nhớ
      debugPrint('Note with id $id not found in memory');
      return null;
    }
  }

  /// Cập nhật một ghi chú đã tồn tại
  /// 
  /// Method này thực hiện validation, update trong database, cập nhật danh sách
  /// trong bộ nhớ, và notify listeners để cập nhật UI.
  /// 
  /// Parameters:
  ///   - note: Note object với dữ liệu mới (phải có id)
  /// 
  /// Returns:
  ///   - Map với keys:
  ///     - 'success': bool - true nếu thành công, false nếu thất bại
  ///     - 'error': String? - thông báo lỗi nếu có
  Future<Map<String, dynamic>> updateNote(Note note) async {
    try {
      // Kiểm tra note có id không
      if (note.id == null) {
        return {
          'success': false,
          'error': 'Không thể cập nhật ghi chú không có id.',
        };
      }

      // Validate title
      final titleError = validateTitle(note.title);
      if (titleError != null) {
        return {
          'success': false,
          'error': titleError,
        };
      }

      // Validate content
      final contentError = validateContent(note.content);
      if (contentError != null) {
        return {
          'success': false,
          'error': contentError,
        };
      }

      // Tạo note mới với timestamp cập nhật
      final updatedNote = note.copyWith(
        title: note.title.trim(),
        content: note.content.trim(),
        timestamp: DateTime.now(),
      );

      // Update trong database
      final rowsAffected = await _dbHelper.updateNote(updatedNote);

      // Kiểm tra kết quả update
      if (rowsAffected == 0) {
        return {
          'success': false,
          'error': 'Không tìm thấy ghi chú hoặc đã xảy ra lỗi.',
        };
      }

      // Cập nhật trong danh sách bộ nhớ
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = updatedNote;
      }

      // Notify listeners để cập nhật UI
      notifyListeners();

      return {
        'success': true,
      };
    } catch (e) {
      debugPrint('Error in updateNote: $e');
      return {
        'success': false,
        'error': 'Đã xảy ra lỗi. Vui lòng thử lại.',
      };
    }
  }

  /// Xóa một ghi chú
  /// 
  /// Method này xóa ghi chú khỏi database, xóa khỏi danh sách trong bộ nhớ,
  /// và notify listeners để cập nhật UI.
  /// 
  /// Parameters:
  ///   - id: id của ghi chú cần xóa
  /// 
  /// Returns:
  ///   - Map với keys:
  ///     - 'success': bool - true nếu thành công, false nếu thất bại
  ///     - 'error': String? - thông báo lỗi nếu có
  Future<Map<String, dynamic>> deleteNote(int id) async {
    try {
      // Xóa khỏi database
      final rowsAffected = await _dbHelper.deleteNote(id);

      // Kiểm tra kết quả delete
      if (rowsAffected == 0) {
        return {
          'success': false,
          'error': 'Không tìm thấy ghi chú hoặc đã xảy ra lỗi.',
        };
      }

      // Xóa khỏi danh sách bộ nhớ
      _notes.removeWhere((note) => note.id == id);

      // Notify listeners để cập nhật UI
      notifyListeners();

      return {
        'success': true,
      };
    } catch (e) {
      debugPrint('Error in deleteNote: $e');
      return {
        'success': false,
        'error': 'Đã xảy ra lỗi. Vui lòng thử lại.',
      };
    }
  }

  /// Validate title input
  /// 
  /// Kiểm tra xem title có rỗng hoặc chỉ chứa khoảng trắng không.
  /// 
  /// Parameters:
  ///   - title: Chuỗi title cần validate
  /// 
  /// Returns:
  ///   - null nếu title hợp lệ
  ///   - String chứa thông báo lỗi bằng tiếng Việt nếu title không hợp lệ
  String? validateTitle(String title) {
    if (title.trim().isEmpty) {
      return "Vui lòng nhập tiêu đề";
    }
    return null;
  }

  /// Validate content input
  /// 
  /// Kiểm tra xem content có rỗng hoặc chỉ chứa khoảng trắng không.
  /// 
  /// Parameters:
  ///   - content: Chuỗi content cần validate
  /// 
  /// Returns:
  ///   - null nếu content hợp lệ
  ///   - String chứa thông báo lỗi bằng tiếng Việt nếu content không hợp lệ
  String? validateContent(String content) {
    if (content.trim().isEmpty) {
      return "Vui lòng nhập nội dung";
    }
    return null;
  }
}
