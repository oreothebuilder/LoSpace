import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String paymentId;
  final String userId;
  final String sessionId;
  final String spaceId;
  final String ownerId;
  final String currency;
  final double amount;
  final String method; // UPI, card, etc
  final String status; // success, failed, etc
  final String gateway;
  final String gatewayPaymentId;
  final String gatewayOrderId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PaymentModel({
    required this.paymentId,
    required this.userId,
    required this.sessionId,
    required this.spaceId,
    required this.ownerId,
    this.currency = 'INR',
    required this.amount,
    required this.method,
    required this.status,
    required this.gateway,
    required this.gatewayPaymentId,
    required this.gatewayOrderId,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      paymentId: doc.id,
      userId: data['userId'] ?? '',
      sessionId: data['sessionId'] ?? '',
      spaceId: data['spaceId'] ?? '',
      ownerId: data['ownerId'] ?? '',
      currency: data['currency'] ?? 'INR',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      method: data['method'] ?? '',
      status: data['status'] ?? '',
      gateway: data['gateway'] ?? '',
      gatewayPaymentId: data['gatewayPaymentId'] ?? '',
      gatewayOrderId: data['gatewayOrderId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'paymentId': paymentId,
      'userId': userId,
      'sessionId': sessionId,
      'spaceId': spaceId,
      'ownerId': ownerId,
      'currency': currency,
      'amount': amount,
      'method': method,
      'status': status,
      'gateway': gateway,
      'gatewayPaymentId': gatewayPaymentId,
      'gatewayOrderId': gatewayOrderId,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
