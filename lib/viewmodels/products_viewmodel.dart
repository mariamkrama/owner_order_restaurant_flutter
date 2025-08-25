import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/product.dart';
import '../services/firebase_service.dart';
import '../services/sqlite_service.dart';

class ProductsViewModel {
  final FirebaseService _firebaseService = FirebaseService();
  final SQLiteService _sqliteService = SQLiteService();
  final _uuid = const Uuid();

  Stream<List<Product>> get products => _firebaseService.getProducts().map(
        (querySnapshot) => querySnapshot.docs
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return Product.fromMap({...data, 'id': doc.id});
            })
            .toList(),
      );

  Future<void> addProduct({
    required String name,
    required String description,
    required double price,
    required String category,
    String? imageUrl,
    String? imageBase64, // إضافة معامل جديد لـ Base64
  }) async {
    try {
      final productData = {
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'createdAt': FieldValue.serverTimestamp(),
      };

      // إضافة رابط الصورة إذا كان موجودًا
      if (imageUrl != null && imageUrl.isNotEmpty) {
        productData['imageUrl'] = imageUrl;
      }

      // إضافة صورة Base64 إذا كانت موجودة
      if (imageBase64 != null && imageBase64.isNotEmpty) {
        productData['imageBase64'] = imageBase64;
      }

      await _firebaseService.addProduct(productData);

      // يمكنك أيضًا إضافة المنتج إلى SQLite إذا كنت بحاجة لذلك
      await _sqliteService.insertProduct(Product(
        id: _uuid.v4(),
        name: name,
        description: description,
        price: price,
        category: category,
        imageUrl: imageUrl,
        imageBase64: imageBase64,
      ));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      final productData = product.toMap();
      productData['updatedAt'] = FieldValue.serverTimestamp();

      await _firebaseService.updateProduct(product.id, productData);

      // تحديث المنتج في SQLite أيضًا إذا لزم الأمر
      await _sqliteService.updateProduct(product);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firebaseService.deleteProduct(productId);
      
      // حذف المنتج من SQLite أيضًا إذا لزم الأمر
      await _sqliteService.deleteProduct(productId);
    } catch (e) {
      throw Exception('فشل في حذف المنتج: $e');
    }
  }

  // دالة مساعدة لتحويل الصورة إلى Base64
  Future<String?> convertImageToBase64(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      print('فشل في تحويل الصورة إلى Base64: $e');
      return null;
    }
  }
}