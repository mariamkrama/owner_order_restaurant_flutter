import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/firebase_service.dart';

class CartViewModel extends ChangeNotifier {
  final List<OrderItem> _items = [];
  // ignore: unused_field
  final FirebaseService _firebaseService = FirebaseService();
  bool _isSubmitting = false;

  List<OrderItem> get items => _items;
  bool get isSubmitting => _isSubmitting;
  double get total => _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => _items.isEmpty;

  void addItem(OrderItem item) {
    final existingItemIndex = _items.indexWhere((i) => i.name == item.name);
    if (existingItemIndex != -1) {
      _items[existingItemIndex].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(OrderItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void updateItemQuantity(OrderItem item, int quantity) {
    item.quantity = quantity;
    if (quantity <= 0) {
      removeItem(item);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // Future<bool> submitOrder(Order order) async {
  //   try {
  //     _isSubmitting = true;
  //     notifyListeners();

  //     await _firebaseService.saveOrder(order.toMap());
  //     clearCart();
  //     return true;
  //   } catch (e) {
  //     return false;
  //   } finally {
  //     _isSubmitting = false;
  //     notifyListeners();
  //   }
  // }

}