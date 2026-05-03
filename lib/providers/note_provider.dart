import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../database/db_helper.dart';

class NoteProvider with ChangeNotifier {
  List<Note> _notes = [];
  final DBHelper _dbHelper = DBHelper();

  List<Note> get notes => _notes;

  Future<void> fetchNotes() async {
    _notes = await _dbHelper.getNotes();
    notifyListeners();
  }

  Future<void> addNote(Note note) async {
    await _dbHelper.insertNote(note);
    await fetchNotes();
  }

  Future<void> updateNote(Note note) async {
    await _dbHelper.updateNote(note);
    await fetchNotes();
  }

  Future<void> deleteNote(int id) async {
    await _dbHelper.deleteNote(id);
    await fetchNotes();
  }
}
