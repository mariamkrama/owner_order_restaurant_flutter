import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show CollectionReference, FieldValue, FirebaseFirestore, QuerySnapshot, Timestamp;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:star_pizza_owner/models/order.dart';
import '../models/category.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _productsCollection = FirebaseFirestore.instance.collection('products');
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // خدمات المصادقة
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('فشل تسجيل الدخول: $e');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // خدمات المنتجات
  Future<void> addProduct(Map<String, dynamic> productData) async {
    try {
      await _productsCollection.add(productData);
    } catch (e) {
      throw Exception('فشل في إضافة المنتج: $e');
    }
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> productData) async {
    try {
      await _productsCollection.doc(productId).update(productData);
    } catch (e) {
      throw Exception('فشل في تحديث المنتج: $e');
    }
  }

  Stream<QuerySnapshot> getProducts() {
    return _productsCollection.snapshots();
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _productsCollection.doc(productId).delete();
    } catch (e) {
      throw Exception('فشل في حذف المنتج: $e');
    }
  }

  // خدمات الطلبات
  Stream<QuerySnapshot> getOrders() {
    return _firestore.collection('orders')
        .orderBy('deliveryTime', descending: true)
        .snapshots();
  }


  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({
          'status': newStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
    } catch (e) {
      throw Exception('فشل في تحديث حالة الطلب: $e');
    }
  }

  // خدمات التقارير
  Future<Map<String, dynamic>> getReportData() async {
    try {
      final completedOrders = await _firestore
          .collection('orders')
          .where('status', isEqualTo: 'مكتمل')
          .get();

      double totalRevenue = 0;
      for (var doc in completedOrders.docs) {
        totalRevenue += (doc.data()['total'] as num).toDouble();
      }

      return {
        'totalRevenue': totalRevenue,
        'completedOrders': completedOrders.size,
        'averageOrderValue': completedOrders.size > 0
            ? totalRevenue / completedOrders.size
            : 0,
      };
    } catch (e) {
      throw Exception('فشل جلب بيانات التقرير: $e');
    }
  }

  // خدمات رفع الصور
  Future<String> uploadImage(String path, List<int> imageBytes) async {
    try {
      final ref = _storage.ref().child(path);
    //  await ref.putData(imageBytes);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('فشل رفع الصورة: $e');
    }
  }

  // Categories Services
  Future<void> addCategory(Category category) async {
    try {
      await _firestore.collection('categories')
          .doc(category.id)
          .set(category.toMap());
    } catch (e) {
      throw Exception('فشل إضافة القسم: $e');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories')
          .doc(categoryId)
          .delete();
    } catch (e) {
      throw Exception('فشل حذف القسم: $e');
    }
  }

  Stream<List<Category>> getCategories() {
    return _firestore.collection('categories')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Category.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }



Future<List<Order>> loadOrders() async {
  try {
    final ordersSnapshot = await FirebaseFirestore.instance
        .collection('orders')
        .get();

    return ordersSnapshot.docs.map((doc) {
      final data = doc.data();
      final orderTimeData = data['orderTime'];
      DateTime orderTime;
      
      if (orderTimeData is Timestamp) {
        orderTime = orderTimeData.toDate();
      } else {
        orderTime = DateTime.now();
      }

      return Order(
        id: doc.id,  // إضافة معرف الطلب من Firestore
        customerName: data['customerName'] ?? '',
        phone: data['phone'] ?? '',
        address: data['address'] ?? '',
        deliveryTime: orderTime,
        notes: data['notes'] ?? '',
        items: (data['items'] as List<dynamic>).map((item) => OrderItem(
          name: item['name'] ?? '',
          price: (item['price'] ?? 0).toDouble(),
          quantity: item['quantity'] ?? 1,
        )).toList(),
        status: data['status'] ?? 'قيد التنفيذ',
      );
    }).toList();
  } catch (e) {
    throw Exception('فشل في تحميل الطلبات: $e');
  }
}
// في ملف firebase_service.dart
Future<void> deleteOrder(String orderId) async {
  try {
    await FirebaseFirestore.instance
        .collection('orders') // اسم المجموعة في فايربيز
        .doc(orderId) // معرف الطلب المراد حذفه
        .delete(); // تنفيذ عملية الحذف

    print('تم حذف الطلب بنجاح: $orderId');
  } catch (e) {
    print('حدث خطأ أثناء حذف الطلب: $e');
    throw Exception('فشل في حذف الطلب: $e'); // يمكنك التعامل مع الخطأ في واجهة المستخدم
  }
}
}