import 'package:flutter_test/flutter_test.dart';
import 'package:simple_note_app/providers/note_provider.dart';
import 'package:simple_note_app/models/note.dart';
import 'package:simple_note_app/database/db_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // Initialize sqflite_ffi for testing
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('NoteProvider Validation Tests', () {
    late NoteProvider provider;

    setUp(() {
      provider = NoteProvider();
    });

    group('validateTitle', () {
      test('should return error message for empty string', () {
        final result = provider.validateTitle('');
        expect(result, equals('Vui lòng nhập tiêu đề'));
      });

      test('should return error message for whitespace-only string', () {
        final result = provider.validateTitle('   ');
        expect(result, equals('Vui lòng nhập tiêu đề'));
      });

      test('should return error message for tabs-only string', () {
        final result = provider.validateTitle('\t\t\t');
        expect(result, equals('Vui lòng nhập tiêu đề'));
      });

      test('should return error message for newlines-only string', () {
        final result = provider.validateTitle('\n\n\n');
        expect(result, equals('Vui lòng nhập tiêu đề'));
      });

      test('should return error message for mixed whitespace string', () {
        final result = provider.validateTitle('  \t\n  ');
        expect(result, equals('Vui lòng nhập tiêu đề'));
      });

      test('should return null for valid title', () {
        final result = provider.validateTitle('My Note Title');
        expect(result, isNull);
      });

      test('should return null for title with leading/trailing whitespace', () {
        final result = provider.validateTitle('  Valid Title  ');
        expect(result, isNull);
      });
    });

    group('validateContent', () {
      test('should return error message for empty string', () {
        final result = provider.validateContent('');
        expect(result, equals('Vui lòng nhập nội dung'));
      });

      test('should return error message for whitespace-only string', () {
        final result = provider.validateContent('   ');
        expect(result, equals('Vui lòng nhập nội dung'));
      });

      test('should return error message for tabs-only string', () {
        final result = provider.validateContent('\t\t\t');
        expect(result, equals('Vui lòng nhập nội dung'));
      });

      test('should return error message for newlines-only string', () {
        final result = provider.validateContent('\n\n\n');
        expect(result, equals('Vui lòng nhập nội dung'));
      });

      test('should return error message for mixed whitespace string', () {
        final result = provider.validateContent('  \t\n  ');
        expect(result, equals('Vui lòng nhập nội dung'));
      });

      test('should return null for valid content', () {
        final result = provider.validateContent('My note content');
        expect(result, isNull);
      });

      test('should return null for content with leading/trailing whitespace', () {
        final result = provider.validateContent('  Valid Content  ');
        expect(result, isNull);
      });
    });
  });

  group('NoteProvider CRUD Operations Tests', () {
    late NoteProvider provider;

    setUp(() async {
      // Reset database trước mỗi test
      await DatabaseHelper.instance.resetDatabase();
      provider = NoteProvider();
      // Load notes to initialize the provider
      await provider.loadNotes();
    });

    tearDown(() async {
      // Clean up sau mỗi test
      await DatabaseHelper.instance.resetDatabase();
    });

    group('createNote', () {
      test('should create note with valid title and content', () async {
        final result = await provider.createNote('Test Title', 'Test Content');
        
        expect(result['success'], isTrue);
        expect(result['id'], isNotNull);
        expect(result['id'], isA<int>());
        expect(result['id']! > 0, isTrue);
        expect(provider.noteCount, equals(1));
      });

      test('should reject empty title', () async {
        final result = await provider.createNote('', 'Test Content');
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Vui lòng nhập tiêu đề'));
        expect(provider.noteCount, equals(0));
      });

      test('should reject whitespace-only title', () async {
        final result = await provider.createNote('   ', 'Test Content');
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Vui lòng nhập tiêu đề'));
        expect(provider.noteCount, equals(0));
      });

      test('should reject empty content', () async {
        final result = await provider.createNote('Test Title', '');
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Vui lòng nhập nội dung'));
        expect(provider.noteCount, equals(0));
      });

      test('should reject whitespace-only content', () async {
        final result = await provider.createNote('Test Title', '   ');
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Vui lòng nhập nội dung'));
        expect(provider.noteCount, equals(0));
      });

      test('should trim title and content before saving', () async {
        final result = await provider.createNote('  Test Title  ', '  Test Content  ');
        
        expect(result['success'], isTrue);
        final note = provider.notes.first;
        expect(note.title, equals('Test Title'));
        expect(note.content, equals('Test Content'));
      });

      test('should add note to beginning of list', () async {
        await provider.createNote('First Note', 'First Content');
        await provider.createNote('Second Note', 'Second Content');
        
        expect(provider.noteCount, equals(2));
        expect(provider.notes.first.title, equals('Second Note'));
        expect(provider.notes.last.title, equals('First Note'));
      });

      test('should set timestamp to current time', () async {
        final beforeCreate = DateTime.now();
        final result = await provider.createNote('Test Title', 'Test Content');
        final afterCreate = DateTime.now();
        
        expect(result['success'], isTrue);
        final note = provider.notes.first;
        expect(note.timestamp.isAfter(beforeCreate.subtract(Duration(seconds: 1))), isTrue);
        expect(note.timestamp.isBefore(afterCreate.add(Duration(seconds: 1))), isTrue);
      });
    });

    group('getNoteById', () {
      test('should return note when it exists', () async {
        final createResult = await provider.createNote('Test Title', 'Test Content');
        final noteId = createResult['id'] as int;
        
        final note = provider.getNoteById(noteId);
        
        expect(note, isNotNull);
        expect(note!.id, equals(noteId));
        expect(note.title, equals('Test Title'));
        expect(note.content, equals('Test Content'));
      });

      test('should return null when note does not exist', () {
        final note = provider.getNoteById(99999);
        
        expect(note, isNull);
      });

      test('should find note among multiple notes', () async {
        await provider.createNote('First Note', 'First Content');
        final result = await provider.createNote('Second Note', 'Second Content');
        await provider.createNote('Third Note', 'Third Content');
        
        final noteId = result['id'] as int;
        final note = provider.getNoteById(noteId);
        
        expect(note, isNotNull);
        expect(note!.title, equals('Second Note'));
      });
    });

    group('updateNote', () {
      test('should update note with valid data', () async {
        final createResult = await provider.createNote('Original Title', 'Original Content');
        final noteId = createResult['id'] as int;
        final originalNote = provider.getNoteById(noteId)!;
        
        final updatedNote = originalNote.copyWith(
          title: 'Updated Title',
          content: 'Updated Content',
        );
        
        final updateResult = await provider.updateNote(updatedNote);
        
        expect(updateResult['success'], isTrue);
        final note = provider.getNoteById(noteId);
        expect(note!.title, equals('Updated Title'));
        expect(note.content, equals('Updated Content'));
      });

      test('should reject note without id', () async {
        final note = Note(
          title: 'Test Title',
          content: 'Test Content',
          timestamp: DateTime.now(),
        );
        
        final result = await provider.updateNote(note);
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Không thể cập nhật ghi chú không có id.'));
      });

      test('should reject empty title', () async {
        final createResult = await provider.createNote('Original Title', 'Original Content');
        final noteId = createResult['id'] as int;
        final originalNote = provider.getNoteById(noteId)!;
        
        final updatedNote = originalNote.copyWith(title: '');
        final result = await provider.updateNote(updatedNote);
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Vui lòng nhập tiêu đề'));
      });

      test('should reject empty content', () async {
        final createResult = await provider.createNote('Original Title', 'Original Content');
        final noteId = createResult['id'] as int;
        final originalNote = provider.getNoteById(noteId)!;
        
        final updatedNote = originalNote.copyWith(content: '');
        final result = await provider.updateNote(updatedNote);
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Vui lòng nhập nội dung'));
      });

      test('should trim title and content before updating', () async {
        final createResult = await provider.createNote('Original Title', 'Original Content');
        final noteId = createResult['id'] as int;
        final originalNote = provider.getNoteById(noteId)!;
        
        final updatedNote = originalNote.copyWith(
          title: '  Updated Title  ',
          content: '  Updated Content  ',
        );
        
        await provider.updateNote(updatedNote);
        
        final note = provider.getNoteById(noteId);
        expect(note!.title, equals('Updated Title'));
        expect(note.content, equals('Updated Content'));
      });

      test('should update timestamp to current time', () async {
        final createResult = await provider.createNote('Original Title', 'Original Content');
        final noteId = createResult['id'] as int;
        final originalNote = provider.getNoteById(noteId)!;
        final originalTimestamp = originalNote.timestamp;
        
        // Wait a bit to ensure timestamp difference
        await Future.delayed(Duration(milliseconds: 100));
        
        final updatedNote = originalNote.copyWith(
          title: 'Updated Title',
          content: 'Updated Content',
        );
        
        await provider.updateNote(updatedNote);
        
        final note = provider.getNoteById(noteId);
        expect(note!.timestamp.isAfter(originalTimestamp), isTrue);
      });

      test('should maintain note count after update', () async {
        await provider.createNote('First Note', 'First Content');
        final createResult = await provider.createNote('Second Note', 'Second Content');
        await provider.createNote('Third Note', 'Third Content');
        
        final noteId = createResult['id'] as int;
        final originalNote = provider.getNoteById(noteId)!;
        final updatedNote = originalNote.copyWith(title: 'Updated Second Note');
        
        await provider.updateNote(updatedNote);
        
        expect(provider.noteCount, equals(3));
      });
    });

    group('deleteNote', () {
      test('should delete existing note', () async {
        final createResult = await provider.createNote('Test Title', 'Test Content');
        final noteId = createResult['id'] as int;
        
        expect(provider.noteCount, equals(1));
        
        final deleteResult = await provider.deleteNote(noteId);
        
        expect(deleteResult['success'], isTrue);
        expect(provider.noteCount, equals(0));
        expect(provider.getNoteById(noteId), isNull);
      });

      test('should return error when note does not exist', () async {
        final result = await provider.deleteNote(99999);
        
        expect(result['success'], isFalse);
        expect(result['error'], equals('Không tìm thấy ghi chú hoặc đã xảy ra lỗi.'));
      });

      test('should delete correct note among multiple notes', () async {
        await provider.createNote('First Note', 'First Content');
        final result = await provider.createNote('Second Note', 'Second Content');
        await provider.createNote('Third Note', 'Third Content');
        
        final noteId = result['id'] as int;
        expect(provider.noteCount, equals(3));
        
        await provider.deleteNote(noteId);
        
        expect(provider.noteCount, equals(2));
        expect(provider.getNoteById(noteId), isNull);
        expect(provider.notes.any((n) => n.title == 'First Note'), isTrue);
        expect(provider.notes.any((n) => n.title == 'Third Note'), isTrue);
      });

      test('should handle deleting all notes', () async {
        final result1 = await provider.createNote('First Note', 'First Content');
        final result2 = await provider.createNote('Second Note', 'Second Content');
        
        await provider.deleteNote(result1['id'] as int);
        await provider.deleteNote(result2['id'] as int);
        
        expect(provider.noteCount, equals(0));
      });
    });

    group('State Management', () {
      test('should notify listeners after createNote', () async {
        int notifyCount = 0;
        provider.addListener(() {
          notifyCount++;
        });
        
        await provider.createNote('Test Title', 'Test Content');
        
        expect(notifyCount, equals(1));
      });

      test('should notify listeners after updateNote', () async {
        final createResult = await provider.createNote('Original Title', 'Original Content');
        final noteId = createResult['id'] as int;
        
        int notifyCount = 0;
        provider.addListener(() {
          notifyCount++;
        });
        
        final originalNote = provider.getNoteById(noteId)!;
        final updatedNote = originalNote.copyWith(title: 'Updated Title');
        await provider.updateNote(updatedNote);
        
        expect(notifyCount, equals(1));
      });

      test('should notify listeners after deleteNote', () async {
        final createResult = await provider.createNote('Test Title', 'Test Content');
        final noteId = createResult['id'] as int;
        
        int notifyCount = 0;
        provider.addListener(() {
          notifyCount++;
        });
        
        await provider.deleteNote(noteId);
        
        expect(notifyCount, equals(1));
      });

      test('should not notify listeners when validation fails', () async {
        int notifyCount = 0;
        provider.addListener(() {
          notifyCount++;
        });
        
        await provider.createNote('', 'Test Content'); // Invalid title
        
        expect(notifyCount, equals(0));
      });
    });
  });
}
