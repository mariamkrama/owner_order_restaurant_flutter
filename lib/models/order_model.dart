import 'package:cloud_firestore/cloud_firestore.dart';

class OrderI {
  String id;
   List<OrderItem> items;
   String status;
   double total;
   String customerName;
   String phone;
   String address;
   DateTime orderTime;

  OrderI({
    required this.id,
    required this.items,
    required this.status,
    required this.total,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.orderTime,
  });

  factory OrderI.fromMap(Map<String, dynamic> map) {
    try {
      return OrderI(
        id: map['id'] as String,
        items: (map['items'] as List).map((item) => OrderItem.fromMap(item as Map<String, dynamic>)).toList(),
        status: map['status'] as String,
        total: (map['total'] as num).toDouble(),
        customerName: map['customerName'] as String,
        phone: map['phone'] as String,
        address: map['address'] as String,
        orderTime: (map['orderTime'] as Timestamp).toDate(),
      );
    } catch (e) {
      print('خطأ في تحويل البيانات: $e');
      throw Exception('فشل في تحويل البيانات: $e');
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((item) => item.toMap()).toList(),
      'status': status,
      'total': total,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'orderTime': Timestamp.fromDate(orderTime),
    };
  }
}

class OrderItem {
  final String id;
  final String name;  // Remove duplicate
  final double price;
  final String image;
  final int quantity;  // Make it final since it's required in constructor

  OrderItem({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.quantity,  // Change to required
  });

  double get totalPrice => price * quantity;

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      image: map['image'] as String,
      quantity: map['quantity'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image': image,
      'quantity': quantity,
    };
  }
}