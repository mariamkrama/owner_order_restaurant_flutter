class CartItem {
  final String id;
  final String productId;
  final String name;
  final double price;
  final String image;
  int quantity;
  final String? userId; // يمكن استخدامه إذا كان لديك نظام مستخدمين

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.image,
    this.quantity = 1,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'price': price,
      'image': image,
      'quantity': quantity,
      'userId': userId,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] ?? '',
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      image: map['image'] ?? '',
      quantity: map['quantity'] ?? 1,
      userId: map['userId'],
    );
  }
}