import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:simple_note_app/database/db_helper.dart';

void main() {
  // Khởi tạo sqflite_ffi cho testing
  TestWidgetsFlutterBinding.ensureInitialized();
  
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseHelper', () {
    test('Singleton pattern returns same instance', () {
      final instance1 = DatabaseHelper.instance;
      final instance2 = DatabaseHelper.instance;
      
      expect(instance1, same(instance2));
    });
  });
}
