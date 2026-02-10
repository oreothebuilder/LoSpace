import 'package:cloud_firestore/cloud_firestore.dart';

class PayoutModel {
  final String payoutId;
  final String ownerId;
  final String currency;
  final double amount;
  final List<String> sessionIds;
  final String status; // initiated/processing/success/failed
  final DateTime? createdAt;
  final DateTime? processedAt;

  const PayoutModel({
    required this.payoutId,
    required this.ownerId,
    this.currency = 'INR',
    required this.amount,
    required this.sessionIds,
    this.status = 'initiated',
    this.createdAt,
    this.processedAt,
  });

  factory PayoutModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PayoutModel(
      payoutId: doc.id,
      ownerId: data['ownerId'] ?? '',
      currency: data['currency'] ?? 'INR',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      sessionIds: List<String>.from(data['sessionIds'] ?? []),
      status: data['status'] ?? 'initiated',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      processedAt: (data['processedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'payoutId': payoutId,
      'ownerId': ownerId,
      'currency': currency,
      'amount': amount,
      'sessionIds': sessionIds,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'processedAt': processedAt != null
          ? Timestamp.fromDate(processedAt!)
          : null,
    };
  }
}
