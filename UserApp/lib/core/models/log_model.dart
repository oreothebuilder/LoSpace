import 'package:cloud_firestore/cloud_firestore.dart';

class LogModel {
  final String logId;
  final String type;
  final String sessionId;
  final String userId;
  final String spaceId;
  final String ownerId;
  final DateTime? timestamp;
  final Map<String, dynamic> metadata;

  const LogModel({
    required this.logId,
    required this.type,
    required this.sessionId,
    required this.userId,
    required this.spaceId,
    required this.ownerId,
    this.timestamp,
    this.metadata = const {},
  });

  factory LogModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LogModel(
      logId: doc.id,
      type: data['type'] ?? '',
      sessionId: data['sessionId'] ?? '',
      userId: data['userId'] ?? '',
      spaceId: data['spaceId'] ?? '',
      ownerId: data['ownerId'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
      metadata: data['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'logId': logId,
      'type': type,
      'sessionId': sessionId,
      'userId': userId,
      'spaceId': spaceId,
      'ownerId': ownerId,
      'timestamp': timestamp != null
          ? Timestamp.fromDate(timestamp!)
          : FieldValue.serverTimestamp(),
      'metadata': metadata,
    };
  }
}
