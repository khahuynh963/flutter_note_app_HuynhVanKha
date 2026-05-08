import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_note_app/models/note.dart';
import 'package:simple_note_app/providers/note_provider.dart';
import 'package:simple_note_app/screens/note_editor_screen.dart';

void main() {
  group('EditorScreen Delete Functionality Tests', () {
    late NoteProvider noteProvider;

    setUp(() {
      noteProvider = NoteProvider();
    });

    testWidgets('Delete button should be visible in edit mode', (WidgetTester tester) async {
      // Tạo một note để test
      final testNote = Note(
        id: 1,
        title: 'Test Note',
        content: 'Test Content',
        timestamp: DateTime.now(),
      );

      // Build widget với note
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: MaterialApp(
            home: NoteEditorScreen(note: testNote),
          ),
        ),
      );

      // Verify delete button xuất hiện
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('Delete button should not be visible in create mode', (WidgetTester tester) async {
      // Build widget không có note (create mode)
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: const MaterialApp(
            home: NoteEditorScreen(note: null),
          ),
        ),
      );

      // Verify delete button không xuất hiện
      expect(find.byIcon(Icons.delete), findsNothing);
    });

    testWidgets('Tapping delete button should show confirmation dialog', (WidgetTester tester) async {
      // Tạo một note để test
      final testNote = Note(
        id: 1,
        title: 'Test Note',
        content: 'Test Content',
        timestamp: DateTime.now(),
      );

      // Build widget với note
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: MaterialApp(
            home: NoteEditorScreen(note: testNote),
          ),
        ),
      );

      // Tap delete button
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // Verify confirmation dialog xuất hiện
      expect(find.text('Xác nhận xóa'), findsOneWidget);
      expect(find.text('Bạn có chắc chắn muốn xóa ghi chú này?'), findsOneWidget);
      expect(find.text('Hủy'), findsOneWidget);
      expect(find.text('Xác nhận'), findsOneWidget);
    });

    testWidgets('Tapping "Hủy" should close dialog without deleting', (WidgetTester tester) async {
      // Tạo một note để test
      final testNote = Note(
        id: 1,
        title: 'Test Note',
        content: 'Test Content',
        timestamp: DateTime.now(),
      );

      // Build widget với note
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: MaterialApp(
            home: NoteEditorScreen(note: testNote),
          ),
        ),
      );

      // Tap delete button
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      // Tap "Hủy" button
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();

      // Verify dialog đã đóng
      expect(find.text('Xác nhận xóa'), findsNothing);
      
      // Verify vẫn còn ở EditorScreen (không navigate back)
      expect(find.text('Chỉnh Sửa Ghi Chú'), findsOneWidget);
    });

    testWidgets('AppBar title should be "Tạo Ghi Chú" in create mode', (WidgetTester tester) async {
      // Build widget không có note (create mode)
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: const MaterialApp(
            home: NoteEditorScreen(note: null),
          ),
        ),
      );

      // Verify AppBar title
      expect(find.text('Tạo Ghi Chú'), findsOneWidget);
    });

    testWidgets('AppBar title should be "Chỉnh Sửa Ghi Chú" in edit mode', (WidgetTester tester) async {
      // Tạo một note để test
      final testNote = Note(
        id: 1,
        title: 'Test Note',
        content: 'Test Content',
        timestamp: DateTime.now(),
      );

      // Build widget với note
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: MaterialApp(
            home: NoteEditorScreen(note: testNote),
          ),
        ),
      );

      // Verify AppBar title
      expect(find.text('Chỉnh Sửa Ghi Chú'), findsOneWidget);
    });

    testWidgets('TextFields should be pre-populated in edit mode', (WidgetTester tester) async {
      // Tạo một note để test
      final testNote = Note(
        id: 1,
        title: 'Test Note Title',
        content: 'Test Note Content',
        timestamp: DateTime.now(),
      );

      // Build widget với note
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: MaterialApp(
            home: NoteEditorScreen(note: testNote),
          ),
        ),
      );

      // Verify TextFields có dữ liệu từ note
      expect(find.text('Test Note Title'), findsOneWidget);
      expect(find.text('Test Note Content'), findsOneWidget);
    });

    testWidgets('Save button should be visible', (WidgetTester tester) async {
      // Build widget
      await tester.pumpWidget(
        ChangeNotifierProvider<NoteProvider>.value(
          value: noteProvider,
          child: const MaterialApp(
            home: NoteEditorScreen(note: null),
          ),
        ),
      );

      // Verify save button (FloatingActionButton với save icon)
      expect(find.byIcon(Icons.save), findsOneWidget);
    });
  });
}
