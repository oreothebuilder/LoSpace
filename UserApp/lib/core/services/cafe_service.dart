import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cafe_model.dart';

class CafeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch menu items (Mock for now, can be real later)
  Future<List<CafeItem>> fetchMenu() async {
    // In a real app, query 'cafe_items' collection.
    // here we return a mock list simulating a fetch.
    await Future.delayed(const Duration(seconds: 1)); // Network delay

    return [
      CafeItem(
        id: '1',
        name: 'Espresso',
        description: 'Strong and bold coffee',
        price: 150,
        imageUrl: '',
        category: 'Coffee',
      ),
      CafeItem(
        id: '2',
        name: 'Cappuccino',
        description: 'Rich espresso with steamed milk foam',
        price: 200,
        imageUrl: '',
        category: 'Coffee',
      ),
      CafeItem(
        id: '3',
        name: 'Croissant',
        description: 'Buttery flaky pastry',
        price: 180,
        imageUrl: '',
        category: 'Bakery',
      ),
      CafeItem(
        id: '4',
        name: 'Iced Latte',
        description: 'Chilled milk coffee with ice',
        price: 220,
        imageUrl: '',
        category: 'Coffee',
      ),
      CafeItem(
        id: '5',
        name: 'Green Tea',
        description: 'Refreshing hot green tea',
        price: 120,
        imageUrl: '',
        category: 'Tea',
      ),
    ];
  }

  // Place an order
  Future<void> placeOrder(CafeOrder order) async {
    await _firestore.collection('cafe_orders').add(order.toFirestore());
  }
}
