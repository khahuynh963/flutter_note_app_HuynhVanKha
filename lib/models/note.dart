/// Model class đại diện cho một ghi chú trong ứng dụng
/// 
/// Note là một immutable class chứa thông tin về một ghi chú bao gồm:
/// - id: Mã định danh duy nhất (auto-generated bởi database)
/// - title: Tiêu đề ghi chú
/// - content: Nội dung ghi chú
/// - timestamp: Thời gian tạo hoặc cập nhật ghi chú
class Note {
  /// Mã định danh duy nhất của ghi chú (null trước khi insert vào database)
  final int? id;
  
  /// Tiêu đề của ghi chú (không được rỗng)
  final String title;
  
  /// Nội dung của ghi chú (không được rỗng)
  final String content;
  
  /// Thời gian tạo hoặc cập nhật ghi chú
  final DateTime timestamp;

  /// Constructor để tạo một Note object
  /// 
  /// [id] có thể null khi tạo ghi chú mới (sẽ được database tự động generate)
  /// [title] và [content] là required và không được rỗng
  /// [timestamp] là required, thường được set là DateTime.now()
  Note({
    this.id,
    required this.title,
    required this.content,
    required this.timestamp,
  });

  /// Chuyển đổi Note object thành Map để lưu vào database
  /// 
  /// Timestamp được convert sang ISO 8601 string format để lưu trong SQLite
  /// Returns: Map với keys: id, title, content, timestamp
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Factory constructor để tạo Note object từ Map
  /// 
  /// Sử dụng khi đọc dữ liệu từ database
  /// [map] phải chứa các keys: id, title, content, timestamp
  /// Timestamp string (ISO 8601) được parse thành DateTime object
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  /// Tạo một bản sao của Note với các fields được cập nhật
  /// 
  /// Cho phép tạo Note mới với một số fields thay đổi trong khi giữ nguyên các fields khác
  /// Tất cả parameters đều optional, chỉ cần truyền fields muốn thay đổi
  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? timestamp,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// So sánh equality giữa hai Note objects
  /// 
  /// Hai Note được coi là bằng nhau nếu tất cả fields (id, title, content, timestamp) giống nhau
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Note &&
        other.id == id &&
        other.title == title &&
        other.content == content &&
        other.timestamp == timestamp;
  }

  /// Hash code cho Note object
  /// 
  /// Được tính dựa trên tất cả fields để đảm bảo consistency với equality operator
  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        content.hashCode ^
        timestamp.hashCode;
  }
}
