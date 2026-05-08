import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/note_provider.dart';
import 'screens/home_page.dart';

/// Entry point của ứng dụng Simple Note App
/// 
/// Hàm main() khởi chạy ứng dụng Flutter bằng cách gọi runApp()
/// với widget MyApp làm root widget
void main() {
  runApp(const MyApp());
}

/// MyApp là root widget của ứng dụng
/// 
/// Widget này thiết lập Provider cho state management và cấu hình
/// MaterialApp với theme, title, và home screen
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Build method tạo widget tree cho ứng dụng
  /// 
  /// Cấu trúc:
  /// - ChangeNotifierProvider: Cung cấp NoteProvider cho toàn bộ widget tree
  /// - MaterialApp: Cấu hình ứng dụng với Material Design
  /// 
  /// Returns: Widget tree với Provider và MaterialApp
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Tạo instance của NoteProvider và gọi loadNotes() để load dữ liệu từ database
      // Cascade operator (..) cho phép gọi loadNotes() ngay sau khi tạo instance
      create: (context) => NoteProvider()..loadNotes(),
      child: MaterialApp(
        // Tiêu đề ứng dụng (hiển thị trong task switcher)
        title: 'Simple Note App',
        // Tắt banner "Debug" ở góc trên bên phải
        debugShowCheckedModeBanner: false,
        // Cấu hình theme cho ứng dụng
        theme: ThemeData(
          // Màu chủ đạo của ứng dụng
          primarySwatch: Colors.blue,
          // Sử dụng Material Design 3
          useMaterial3: true,
        ),
        // Màn hình chính của ứng dụng
        home: const HomeScreen(),
      ),
    );
  }
}
