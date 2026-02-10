import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String userId;
  final String spaceId;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // 'active', 'completed', 'canceled', 'pending'
  final String userName; // Denormalized for easy display
  final String userPhotoUrl; // Denormalized
  final double totalPrice;
  final double rating;
  final String roomName;

  Booking({
    required this.id,
    required this.userId,
    required this.spaceId,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.userName,
    required this.userPhotoUrl,
    this.totalPrice = 0.0,
    this.rating = 0.0,
    this.roomName = '',
  });

  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Booking(
      id: doc.id,
      userId: data['userId'] ?? '',
      spaceId: data['spaceId'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      status: data['status'] ?? 'active',
      userName: data['userName'] ?? 'Unknown',
      userPhotoUrl: data['userPhotoUrl'] ?? '',
      totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0.0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      roomName: data['roomName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'spaceId': spaceId,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'status': status,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'totalPrice': totalPrice,
      'rating': rating,
      'roomName': roomName,
    };
  }
}
