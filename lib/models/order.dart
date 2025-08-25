import 'package:uuid/uuid.dart';
class OrderItem {
  final String name;
  final double price;
  int quantity;

  OrderItem({
    required this.name,
    required this.price,
    required this.quantity,
  });

  double get totalPrice => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
      'totalPrice': totalPrice,
    };
  }
}

class Order {
   final String id;
  final String customerName;
  final String phone;
  final String address;
  final DateTime deliveryTime;
  final String notes;
  final List<OrderItem> items;
  final String status;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.deliveryTime,
    required this.notes,
    required this.items,
    this.status = 'pending',
    DateTime? createdAt,
  }) : this.createdAt = createdAt ?? DateTime.now();

  double get total => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'deliveryTime': deliveryTime.toIso8601String(),
      'notes': notes,
      'items': items.map((item) => item.toMap()).toList(),
      'total': total,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}