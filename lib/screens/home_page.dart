import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';
import '../widgets/note_card.dart';
import '../models/note.dart';
import 'note_editor_screen.dart';

/// HomeScreen widget - Màn hình chính hiển thị danh sách ghi chú
/// 
/// HomeScreen là StatelessWidget sử dụng Consumer&lt;NoteProvider&gt; để
/// lắng nghe thay đổi dữ liệu và tự động cập nhật UI. Màn hình này
/// hiển thị danh sách ghi chú hoặc empty state khi chưa có ghi chú nào.
/// 
/// **Validates: Requirements 4.1, 4.3, 4.4, 4.5, 5.1, 5.2, 8.5, 8.6, 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 14.5, 14.9**
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Build widget hiển thị empty state khi chưa có ghi chú
  /// 
  /// Hiển thị text "Chưa có ghi chú nào" ở giữa màn hình
  /// khi danh sách ghi chú rỗng
  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'Chưa có ghi chú nào',
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  /// Build widget hiển thị danh sách ghi chú
  /// 
  /// Sử dụng ListView.builder để hiển thị danh sách NoteCard
  /// một cách hiệu quả với lazy loading
  /// 
  /// Parameters:
  ///   - context: BuildContext để navigate
  ///   - notes: Danh sách các Note cần hiển thị
  Widget _buildNoteList(BuildContext context, List<Note> notes) {
    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteCard(
          note: note,
          // Handle tap trên NoteCard để navigate đến EditorScreen với note được chọn
          onTap: () => _navigateToEditor(context, note: note),
        );
      },
    );
  }

  /// Navigate đến EditorScreen
  /// 
  /// Method này điều hướng đến EditorScreen để tạo ghi chú mới
  /// hoặc chỉnh sửa ghi chú đã chọn
  /// 
  /// Parameters:
  ///   - context: BuildContext để thực hiện navigation
  ///   - note: Note object cần chỉnh sửa (null nếu tạo mới)
  void _navigateToEditor(BuildContext context, {Note? note}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(note: note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar với title "Ghi Chú Của Tôi"
      appBar: AppBar(
        title: const Text('Ghi Chú Của Tôi'),
        centerTitle: true,
      ),
      // Body sử dụng Consumer<NoteProvider> để lắng nghe thay đổi dữ liệu
      body: Consumer<NoteProvider>(
        builder: (context, noteProvider, child) {
          // Hiển thị empty state nếu danh sách rỗng
          if (noteProvider.noteCount == 0) {
            return _buildEmptyState();
          }
          // Hiển thị danh sách ghi chú
          return _buildNoteList(context, noteProvider.notes);
        },
      ),
      // FloatingActionButton với add icon để tạo ghi chú mới
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEditor(context),
        tooltip: 'Tạo ghi chú mới',
        child: const Icon(Icons.add),
      ),
    );
  }
}
