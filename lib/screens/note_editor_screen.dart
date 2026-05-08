import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';

/// EditorScreen widget cho phép tạo mới hoặc chỉnh sửa ghi chú
/// 
/// Widget này hoạt động ở hai chế độ:
/// - Create mode: khi note = null, hiển thị form trống để tạo ghi chú mới
/// - Edit mode: khi note != null, hiển thị form với dữ liệu ghi chú hiện có để chỉnh sửa
class NoteEditorScreen extends StatefulWidget {
  /// Ghi chú cần chỉnh sửa (null nếu đang tạo ghi chú mới)
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

/// State class cho EditorScreen quản lý form inputs và validation
class _NoteEditorScreenState extends State<NoteEditorScreen> {
  /// Controller cho TextField tiêu đề
  final _titleController = TextEditingController();
  
  /// Controller cho TextField nội dung
  final _contentController = TextEditingController();
  
  /// GlobalKey cho Form validation
  final _formKey = GlobalKey<FormState>();

  /// Khởi tạo state và pre-populate fields nếu đang ở edit mode
  @override
  void initState() {
    super.initState();
    // Nếu đang edit ghi chú hiện có, điền sẵn dữ liệu vào các TextField
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
    }
  }

  /// Dispose controllers khi widget bị remove khỏi widget tree
  /// 
  /// Điều này quan trọng để tránh memory leaks
  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  /// Xóa ghi chú hiện có
  /// 
  /// Method này gọi deleteNote() từ NoteProvider để xóa ghi chú khỏi database
  /// và in-memory list. Sau khi xóa thành công, navigate back về HomeScreen.
  /// Nếu có lỗi, hiển thị SnackBar với thông báo lỗi.
  Future<void> _deleteNote() async {
    // Chỉ có thể xóa ghi chú đã tồn tại (có id)
    if (widget.note?.id == null) {
      return;
    }

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    final result = await noteProvider.deleteNote(widget.note!.id!);

    // Kiểm tra widget còn mounted trước khi sử dụng context
    if (!mounted) return;

    if (result['success']) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'] ?? 'Đã xảy ra lỗi')),
      );
    }
  }

  /// Hiển thị dialog xác nhận xóa ghi chú
  /// 
  /// Dialog này có hai buttons:
  /// - "Hủy": đóng dialog và giữ nguyên ghi chú
  /// - "Xác nhận": gọi _deleteNote() để xóa ghi chú
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc chắn muốn xóa ghi chú này?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Đóng dialog
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Đóng dialog
                _deleteNote(); // Xóa ghi chú
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }

  /// Lưu ghi chú (tạo mới hoặc cập nhật)
  /// 
  /// Method này xử lý cả create mode và edit mode:
  /// - Validate form trước khi lưu
  /// - Create mode: gọi createNote() để tạo ghi chú mới
  /// - Edit mode: gọi updateNote() để cập nhật ghi chú hiện có
  /// 
  /// Sau khi lưu thành công, navigate back về HomeScreen
  /// Nếu có lỗi, hiển thị SnackBar với thông báo lỗi
  Future<void> _saveNote() async {
    // Validate form trước khi lưu
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    if (widget.note == null) {
      // Tạo ghi chú mới
      final result = await noteProvider.createNote(title, content);
      
      // Kiểm tra widget còn mounted trước khi sử dụng context
      if (!mounted) return;
      
      if (result['success']) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['error'] ?? 'Đã xảy ra lỗi')),
        );
      }
    } else {
      // Cập nhật ghi chú hiện có
      final updatedNote = widget.note!.copyWith(
        title: title,
        content: content,
      );
      
      final result = await noteProvider.updateNote(updatedNote);
      
      // Kiểm tra widget còn mounted trước khi sử dụng context
      if (!mounted) return;
      
      if (result['success']) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['error'] ?? 'Đã xảy ra lỗi')),
        );
      }
    }
  }

  /// Validator cho TextField tiêu đề
  /// 
  /// Kiểm tra xem title có rỗng hoặc chỉ chứa khoảng trắng không
  /// Returns: null nếu hợp lệ, error message nếu không hợp lệ
  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tiêu đề';
    }
    return null;
  }

  /// Validator cho TextField nội dung
  /// 
  /// Kiểm tra xem content có rỗng hoặc chỉ chứa khoảng trắng không
  /// Returns: null nếu hợp lệ, error message nếu không hợp lệ
  String? _validateContent(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập nội dung';
    }
    return null;
  }

  /// Build UI cho EditorScreen
  /// 
  /// Hiển thị:
  /// - AppBar với title tùy theo mode (create/edit), delete button (chỉ edit mode)
  /// - Form widget với validators
  /// - TextFormField cho tiêu đề với validator
  /// - TextFormField cho nội dung (multiline, expandable) với validator
  /// - FloatingActionButton cho save action
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Tạo Ghi Chú' : 'Chỉnh Sửa Ghi Chú'),
        actions: [
          // Hiển thị delete button chỉ khi đang ở edit mode
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteConfirmation,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // TextFormField cho tiêu đề với validator
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Tiêu đề',
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                validator: _validateTitle,
              ),
              const SizedBox(height: 16),
              // TextFormField cho nội dung (multiline, expandable) với validator
              Expanded(
                child: TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    hintText: 'Nội dung',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  validator: _validateContent,
                ),
              ),
            ],
          ),
        ),
      ),
      // FloatingActionButton cho save action
      floatingActionButton: FloatingActionButton(
        onPressed: _saveNote,
        child: const Icon(Icons.save),
      ),
    );
  }
}
