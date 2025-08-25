import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../services/firebase_service.dart';
import '../services/sqlite_service.dart';

class CategoriesViewModel {
  final FirebaseService _firebaseService = FirebaseService();
  final SQLiteService _sqliteService = SQLiteService();
  final _uuid = const Uuid();

  Stream<List<Category>> get categories => _firebaseService.getCategories();

  Future<void> addCategory(String name) async {
    final category = Category(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );

    // حفظ في Firebase
    await _firebaseService.addCategory(category);
    
    // حفظ في SQLite
    await _sqliteService.addCategory(category);
  }

  Future<void> deleteCategory(String categoryId) async {
    // حذف من Firebase
    await _firebaseService.deleteCategory(categoryId);
    
    // حذف من SQLite
    await _sqliteService.deleteCategory(categoryId);
  }
}