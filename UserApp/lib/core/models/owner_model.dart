import 'package:cloud_firestore/cloud_firestore.dart';

class OwnerModel {
  final String ownerId;
  final String ownerName;
  final String phone;
  final String email;
  final DateTime? dob;
  final String aadharUrl;
  final String kycStatus; // pending/verified/rejected
  final DateTime? kycVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final bool isBlocked;

  const OwnerModel({
    required this.ownerId,
    required this.ownerName,
    required this.phone,
    required this.email,
    this.dob,
    this.aadharUrl = '',
    this.kycStatus = 'pending',
    this.kycVerifiedAt,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.isBlocked = false,
  });

  factory OwnerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OwnerModel(
      ownerId: doc.id,
      ownerName: data['ownerName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      dob: (data['dob'] as Timestamp?)?.toDate(),
      aadharUrl: data['aadharUrl'] ?? '',
      kycStatus: data['kycStatus'] ?? 'pending',
      kycVerifiedAt: (data['kycVerifiedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      isActive: data['isActive'] ?? true,
      isBlocked: data['isBlocked'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'phone': phone,
      'email': email,
      'dob': dob != null ? Timestamp.fromDate(dob!) : null,
      'aadharUrl': aadharUrl,
      'kycStatus': kycStatus,
      'kycVerifiedAt': kycVerifiedAt != null
          ? Timestamp.fromDate(kycVerifiedAt!)
          : null,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'isActive': isActive,
      'isBlocked': isBlocked,
    };
  }
}
