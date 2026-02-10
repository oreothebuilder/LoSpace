import 'package:cloud_firestore/cloud_firestore.dart';

class Registration {
  final String id;
  final String ownerName;
  final String phone;
  final String spaceName;
  final int capacity;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final String status; // 'pending', 'approved', 'rejected'

  Registration({
    required this.id,
    required this.ownerName,
    required this.phone,
    required this.spaceName,
    required this.capacity,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerName': ownerName,
      'phone': phone,
      'spaceName': spaceName,
      'capacity': capacity,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }

  Registration copyWith({
    String? id,
    String? ownerName,
    String? phone,
    String? spaceName,
    int? capacity,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    String? status,
  }) {
    return Registration(
      id: id ?? this.id,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      spaceName: spaceName ?? this.spaceName,
      capacity: capacity ?? this.capacity,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  factory Registration.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Registration(
      id: doc.id,
      ownerName: data['ownerName'] ?? '',
      phone: data['phone'] ?? '',
      spaceName: data['spaceName'] ?? '',
      capacity: data['capacity'] ?? 0,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
    );
  }
}
