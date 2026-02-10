import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String id;
  final String userId;
  final String spaceId;
  final String issue;
  final String status; // 'open', 'working', 'fixed', 'cant_fix'
  final DateTime createdAt;
  final String userName; // Denormalized
  final String userPhotoUrl; // Denormalized
  final String unit; // e.g. 'Unit 4B'

  Ticket({
    required this.id,
    required this.userId,
    required this.spaceId,
    required this.issue,
    required this.status,
    required this.createdAt,
    required this.userName,
    required this.userPhotoUrl,
    required this.unit,
  });

  factory Ticket.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Ticket(
      id: doc.id,
      userId: data['userId'] ?? '',
      spaceId: data['spaceId'] ?? '',
      issue: data['issue'] ?? '',
      status: data['status'] ?? 'open',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      userName: data['userName'] ?? 'Unknown User',
      userPhotoUrl: data['userPhotoUrl'] ?? '',
      unit: data['unit'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'spaceId': spaceId,
      'issue': issue,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'unit': unit,
    };
  }
}
