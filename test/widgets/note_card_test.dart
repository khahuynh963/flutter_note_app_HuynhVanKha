import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_note_app/models/note.dart';
import 'package:simple_note_app/widgets/note_card.dart';

void main() {
  group('NoteCard Widget Tests', () {
    // Test note với nội dung ngắn
    final testNoteShort = Note(
      id: 1,
      title: 'Test Note',
      content: 'This is a short content',
      timestamp: DateTime(2024, 1, 15, 14, 30),
    );

    // Test note với nội dung dài (hơn 100 ký tự)
    final testNoteLong = Note(
      id: 2,
      title: 'Long Note',
      content: 'This is a very long content that exceeds 100 characters. '
          'It should be truncated with ellipsis at the end. '
          'This helps keep the card compact and readable.',
      timestamp: DateTime(2024, 1, 15, 14, 30),
    );

    testWidgets('Hiển thị tiêu đề in đậm', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteShort,
              onTap: () {},
            ),
          ),
        ),
      );

      // Tìm Text widget chứa tiêu đề
      final titleFinder = find.text('Test Note');
      expect(titleFinder, findsOneWidget);

      // Verify title is bold
      final titleWidget = tester.widget<Text>(titleFinder);
      expect(titleWidget.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('Hiển thị nội dung preview', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteShort,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify content is displayed
      expect(find.text('This is a short content'), findsOneWidget);
    });

    testWidgets('Truncate nội dung dài với ellipsis', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteLong,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify content is truncated (should end with ...)
      final contentFinder = find.textContaining('This is a very long content');
      expect(contentFinder, findsOneWidget);

      // Get the actual text displayed
      final textWidget = tester.widget<Text>(contentFinder);
      final displayedText = textWidget.data!;
      
      // Verify it's truncated to ~100 characters + "..."
      expect(displayedText.length, lessThanOrEqualTo(104)); // 100 + "..."
      expect(displayedText.endsWith('...'), isTrue);
    });

    testWidgets('Hiển thị timestamp đã format (dd/MM/yyyy HH:mm)', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteShort,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify timestamp is formatted correctly
      expect(find.text('15/01/2024 14:30'), findsOneWidget);
    });

    testWidgets('onTap callback được gọi khi tap vào card', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteShort,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      // Tap on the card
      await tester.tap(find.byType(InkWell));
      await tester.pump();

      // Verify callback was called
      expect(tapped, isTrue);
    });

    testWidgets('Card có elevation và styling đúng', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteShort,
              onTap: () {},
            ),
          ),
        ),
      );

      // Find the Card widget
      final cardFinder = find.byType(Card);
      expect(cardFinder, findsOneWidget);

      // Verify Card properties
      final card = tester.widget<Card>(cardFinder);
      expect(card.elevation, 2);
      expect(card.margin, const EdgeInsets.symmetric(horizontal: 16, vertical: 8));
    });

    testWidgets('Sử dụng Column layout với spacing đúng', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NoteCard(
              note: testNoteShort,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify Column exists
      final columnFinder = find.descendant(
        of: find.byType(InkWell),
        matching: find.byType(Column),
      );
      expect(columnFinder, findsOneWidget);

      // Verify SizedBox spacing exists
      final sizedBoxFinder = find.descendant(
        of: columnFinder,
        matching: find.byType(SizedBox),
      );
      expect(sizedBoxFinder, findsNWidgets(2)); // 2 SizedBox for spacing
    });
  });
}
