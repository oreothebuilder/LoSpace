import 'package:cloud_firestore/cloud_firestore.dart';

class CafeItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isAvailable;

  CafeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isAvailable = true,
  });

  factory CafeItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CafeItem(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? 'Beverage',
      isAvailable: data['isAvailable'] ?? true,
    );
  }
}

class CafeOrder {
  final String orderId;
  final String sessionId;
  final String userId;
  final List<CafeOrderItem> items;
  final double totalAmount;
  final String status; // 'preparing', 'ready', 'delivered', 'cancelled'
  final DateTime createdAt;

  CafeOrder({
    required this.orderId,
    required this.sessionId,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'sessionId': sessionId,
      'userId': userId,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class CafeOrderItem {
  final String itemId;
  final String name;
  final int quantity;
  final double price;

  CafeOrderItem({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }
}
