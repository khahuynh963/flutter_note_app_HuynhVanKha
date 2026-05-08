import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

/// Widget hiển thị một ghi chú trong danh sách
/// 
/// NoteCard là một StatelessWidget tái sử dụng để hiển thị thông tin
/// của một ghi chú bao gồm tiêu đề, nội dung preview, và timestamp.
/// Widget này sử dụng Material Design với Card và InkWell để tạo
/// hiệu ứng tương tác khi người dùng tap vào.
class NoteCard extends StatelessWidget {
  /// Đối tượng Note cần hiển thị
  final Note note;
  
  /// Callback được gọi khi người dùng tap vào card
  final VoidCallback onTap;

  /// Constructor cho NoteCard
  /// 
  /// [note] là ghi chú cần hiển thị (required)
  /// [onTap] là callback xử lý sự kiện tap (required)
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

  /// Format timestamp thành chuỗi dạng "dd/MM/yyyy HH:mm"
  /// 
  /// Sử dụng intl package để format DateTime theo định dạng Việt Nam
  /// Ví dụ: 15/01/2024 14:30
  String _formatTimestamp(DateTime timestamp) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return formatter.format(timestamp);
  }

  /// Tạo preview của nội dung ghi chú
  /// 
  /// Nếu nội dung dài hơn 100 ký tự, cắt ngắn và thêm "..." ở cuối
  /// Nếu ngắn hơn hoặc bằng 100 ký tự, hiển thị toàn bộ
  String _getContentPreview() {
    const maxLength = 100;
    if (note.content.length <= maxLength) {
      return note.content;
    }
    return '${note.content.substring(0, maxLength)}...';
  }

  /// Build widget hiển thị tiêu đề ghi chú
  /// 
  /// Tiêu đề được hiển thị in đậm (bold) với font size 16
  Widget _buildTitle() {
    return Text(
      note.title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Build widget hiển thị preview nội dung ghi chú
  /// 
  /// Nội dung được truncate nếu quá dài (max ~100 characters)
  Widget _buildContentPreview() {
    return Text(
      _getContentPreview(),
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black87,
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Build widget hiển thị timestamp đã được format
  /// 
  /// Timestamp hiển thị với font size nhỏ hơn và màu xám
  Widget _buildTimestamp() {
    return Text(
      _formatTimestamp(note.timestamp),
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      // Elevation tạo bóng đổ cho card
      elevation: 2,
      // Margin tạo khoảng cách giữa các card
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        // InkWell tạo hiệu ứng ripple khi tap
        onTap: onTap,
        child: Padding(
          // Padding bên trong card
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị tiêu đề
              _buildTitle(),
              const SizedBox(height: 8),
              // Hiển thị preview nội dung
              _buildContentPreview(),
              const SizedBox(height: 8),
              // Hiển thị timestamp
              _buildTimestamp(),
            ],
          ),
        ),
      ),
    );
  }
}
