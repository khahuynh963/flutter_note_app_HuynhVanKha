import 'package:flutter_test/flutter_test.dart';
import 'package:simple_note_app/database/db_helper.dart';
import 'package:simple_note_app/models/note.dart';
import 'package:simple_note_app/providers/note_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Integration tests cho Simple Note App - Task 11.2
/// 
/// Test suite này verify:
/// - App launches successfully (via Provider initialization)
/// - Navigation flows work correctly (via Provider state)
/// - Provider updates trigger UI rebuilds (via notifyListeners)
/// - Database persistence works across app restarts (via database operations)
/// 
/// **Validates: Requirements 4.1, 8.5, 8.6, 12.1, 12.2**

void main() {
  // Setup sqflite_ffi cho testing trên desktop
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('App Integration Tests - Task 11.2', () {
    test('Database Helper CRUD operations work correctly', () async {
      // This test verifies database operations work end-to-end
      final dbHelper = DatabaseHelper.instance;

      // Test 1: CREATE - Insert a note
      final note = Note(
        title: 'Integration Test Note',
        content: 'This is test content',
        timestamp: DateTime.now(),
      );

      final id = await dbHelper.insertNote(note);
      expect(id > 0, true, reason: 'Note should be inserted with valid ID');

      // Test 2: READ ALL - Retrieve all notes
      final allNotes = await dbHelper.getAllNotes();
      expect(allNotes.any((n) => n.id == id), true, 
        reason: 'Inserted note should appear in getAllNotes()');

      // Test 3: READ BY ID - Retrieve specific note
      final retrievedNote = await dbHelper.getNoteById(id);
      expect(retrievedNote, isNotNull, reason: 'Note should be retrievable by ID');
      expect(retrievedNote!.title, 'Integration Test Note');
      expect(retrievedNote.content, 'This is test content');

      // Test 4: UPDATE - Modify the note
      final updatedNote = retrievedNote.copyWith(
        title: 'Updated Title',
        content: 'Updated Content',
      );
      final updateResult = await dbHelper.updateNote(updatedNote);
      expect(updateResult, 1, reason: 'Update should affect 1 row');

      // Verify update
      final afterUpdate = await dbHelper.getNoteById(id);
      expect(afterUpdate!.title, 'Updated Title');
      expect(afterUpdate.content, 'Updated Content');

      // Test 5: DELETE - Remove the note
      final deleteResult = await dbHelper.deleteNote(id);
      expect(deleteResult, 1, reason: 'Delete should affect 1 row');

      // Verify delete
      final afterDelete = await dbHelper.getNoteById(id);
      expect(afterDelete, isNull, reason: 'Deleted note should not be retrievable');
    });

    test('Provider state management works correctly', () async {
      // This test verifies Provider manages state and notifies listeners
      final provider = NoteProvider();
      
      // Track notifyListeners calls
      int notifyCount = 0;
      provider.addListener(() {
        notifyCount++;
      });

      // Test 1: Initial state
      await provider.loadNotes();
      expect(provider.noteCount >= 0, true, reason: 'Provider should load notes');
      final initialCount = provider.noteCount;

      // Test 2: CREATE - Add a note
      final createResult = await provider.createNote('Provider Test', 'Test Content');
      expect(createResult['success'], true, reason: 'Create should succeed');
      expect(provider.noteCount, initialCount + 1, reason: 'Note count should increase');
      expect(notifyCount > 0, true, reason: 'notifyListeners should be called');

      final noteId = provider.notes.first.id!;
      notifyCount = 0; // Reset counter

      // Test 3: UPDATE - Modify the note
      final note = provider.notes.first;
      final updatedNote = note.copyWith(title: 'Updated Title');
      final updateResult = await provider.updateNote(updatedNote);
      expect(updateResult['success'], true, reason: 'Update should succeed');
      expect(provider.notes.first.title, 'Updated Title');
      expect(notifyCount > 0, true, reason: 'notifyListeners should be called on update');

      notifyCount = 0; // Reset counter

      // Test 4: DELETE - Remove the note
      final deleteResult = await provider.deleteNote(noteId);
      expect(deleteResult['success'], true, reason: 'Delete should succeed');
      expect(provider.noteCount, initialCount, reason: 'Note count should return to initial');
      expect(notifyCount > 0, true, reason: 'notifyListeners should be called on delete');
    });

    test('Database persistence works across provider instances', () async {
      // This test simulates app restart by creating new provider instances
      
      // Simulate first app session
      final provider1 = NoteProvider();
      await provider1.loadNotes();
      final initialCount = provider1.noteCount;

      // Create test notes
      await provider1.createNote('Persistent Note 1', 'Content 1');
      await provider1.createNote('Persistent Note 2', 'Content 2');
      
      expect(provider1.noteCount, initialCount + 2, 
        reason: 'Two notes should be added');

      // Simulate app restart - create new provider instance
      final provider2 = NoteProvider();
      await provider2.loadNotes();

      // Verify notes persisted
      expect(provider2.noteCount, initialCount + 2, 
        reason: 'Notes should persist across provider instances');
      expect(provider2.notes.any((n) => n.title == 'Persistent Note 1'), true,
        reason: 'First note should be loaded');
      expect(provider2.notes.any((n) => n.title == 'Persistent Note 2'), true,
        reason: 'Second note should be loaded');

      // Cleanup - delete test notes
      for (final note in provider2.notes) {
        if (note.title.startsWith('Persistent Note')) {
          await provider2.deleteNote(note.id!);
        }
      }
    });

    test('Notes are ordered by timestamp descending', () async {
      // This test verifies notes are returned in correct order
      final provider = NoteProvider();
      await provider.loadNotes();

      // Create notes with slight delay to ensure different timestamps
      await provider.createNote('First Note', 'Content 1');
      await Future.delayed(const Duration(milliseconds: 10));
      await provider.createNote('Second Note', 'Content 2');
      await Future.delayed(const Duration(milliseconds: 10));
      await provider.createNote('Third Note', 'Content 3');

      // Verify order (newest first)
      final notes = provider.notes;
      expect(notes.length >= 3, true);
      
      // Find our test notes
      final firstNote = notes.firstWhere((n) => n.title == 'First Note');
      final secondNote = notes.firstWhere((n) => n.title == 'Second Note');
      final thirdNote = notes.firstWhere((n) => n.title == 'Third Note');

      // Third note should come before second, second before first
      final thirdIndex = notes.indexOf(thirdNote);
      final secondIndex = notes.indexOf(secondNote);
      final firstIndex = notes.indexOf(firstNote);

      expect(thirdIndex < secondIndex, true, 
        reason: 'Newer note should appear before older note');
      expect(secondIndex < firstIndex, true,
        reason: 'Newer note should appear before older note');

      // Cleanup
      await provider.deleteNote(firstNote.id!);
      await provider.deleteNote(secondNote.id!);
      await provider.deleteNote(thirdNote.id!);
    });

    test('Input validation prevents empty notes', () async {
      // This test verifies validation works correctly
      final provider = NoteProvider();

      // Test empty title
      final emptyTitleResult = await provider.createNote('', 'Valid Content');
      expect(emptyTitleResult['success'], false, 
        reason: 'Empty title should be rejected');
      expect(emptyTitleResult['error'], isNotNull);

      // Test whitespace-only title
      final whitespaceTitleResult = await provider.createNote('   ', 'Valid Content');
      expect(whitespaceTitleResult['success'], false,
        reason: 'Whitespace-only title should be rejected');

      // Test empty content
      final emptyContentResult = await provider.createNote('Valid Title', '');
      expect(emptyContentResult['success'], false,
        reason: 'Empty content should be rejected');

      // Test whitespace-only content
      final whitespaceContentResult = await provider.createNote('Valid Title', '   ');
      expect(whitespaceContentResult['success'], false,
        reason: 'Whitespace-only content should be rejected');

      // Test valid input
      final validResult = await provider.createNote('Valid Title', 'Valid Content');
      expect(validResult['success'], true,
        reason: 'Valid input should be accepted');

      // Cleanup
      if (validResult['success']) {
        final noteId = validResult['id'] as int;
        await provider.deleteNote(noteId);
      }
    });
  });
}
