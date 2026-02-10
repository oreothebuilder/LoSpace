import 'package:cloud_firestore/cloud_firestore.dart';

enum SessionStatus { upcoming, active, completed, cancelled, no_show, expired }

enum ReviewStatus { pending, done, not_required }

class SessionModel {
  final String sessionId;
  final String userId;
  final String userNameSnapshot;
  final String userPhotoSnapshot;
  final String spaceId;
  final String spaceNameSnapshot;
  final double? spaceLatitudeSnapshot;
  final double? spaceLongitudeSnapshot;
  final String ownerId;

  // Booking plan
  final DateTime? expectedEnterTime;
  final int expectedDurationMinutes;
  final DateTime? expectedExitTime;

  // Actual usage
  final DateTime? punchInTime;
  final DateTime? punchOutTime;
  final int actualDurationMinutes;

  // Financials
  final int billedMinutes;
  final int pricePerHourSnapshot;
  final double amount;
  final double platformFee;
  final double payoutToOwner;

  final SessionStatus status;
  final ReviewStatus reviewStatus;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SessionModel({
    required this.sessionId,
    required this.userId,
    required this.userNameSnapshot,
    required this.userPhotoSnapshot,
    required this.spaceId,
    required this.spaceNameSnapshot,
    this.spaceLatitudeSnapshot,
    this.spaceLongitudeSnapshot,
    required this.ownerId,
    this.expectedEnterTime,
    this.expectedDurationMinutes = 0,
    this.expectedExitTime,
    this.punchInTime,
    this.punchOutTime,
    this.actualDurationMinutes = 0,
    this.billedMinutes = 0,
    this.pricePerHourSnapshot = 0,
    this.amount = 0.0,
    this.platformFee = 0.0,
    this.payoutToOwner = 0.0,
    this.status = SessionStatus.upcoming,
    this.reviewStatus = ReviewStatus.not_required,
    this.createdAt,
    this.updatedAt,
  });

  factory SessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SessionModel(
      sessionId: doc.id,
      userId: data['userId'] ?? '',
      userNameSnapshot: data['userNameSnapshot'] ?? '',
      userPhotoSnapshot: data['userPhotoSnapshot'] ?? '',
      spaceId: data['spaceId'] ?? '',
      spaceNameSnapshot: data['spaceNameSnapshot'] ?? '',
      spaceLatitudeSnapshot: (data['spaceLatitudeSnapshot'] as num?)
          ?.toDouble(),
      spaceLongitudeSnapshot: (data['spaceLongitudeSnapshot'] as num?)
          ?.toDouble(),
      ownerId: data['ownerId'] ?? '',
      expectedEnterTime: (data['expectedEnterTime'] as Timestamp?)?.toDate(),
      expectedDurationMinutes: data['expectedDurationMinutes'] ?? 0,
      expectedExitTime: (data['expectedExitTime'] as Timestamp?)?.toDate(),
      punchInTime: (data['punchInTime'] as Timestamp?)?.toDate(),
      punchOutTime: (data['punchOutTime'] as Timestamp?)?.toDate(),
      actualDurationMinutes: data['actualDurationMinutes'] ?? 0,
      billedMinutes: data['billedMinutes'] ?? 0,
      pricePerHourSnapshot: data['pricePerHourSnapshot'] ?? 0,
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      platformFee: (data['platformFee'] as num?)?.toDouble() ?? 0.0,
      payoutToOwner: (data['payoutToOwner'] as num?)?.toDouble() ?? 0.0,
      status: SessionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == (data['status'] ?? 'upcoming'),
        orElse: () => SessionStatus.upcoming,
      ),
      reviewStatus: ReviewStatus.values.firstWhere(
        (e) =>
            e.toString().split('.').last ==
            (data['reviewStatus'] ?? 'not_required'),
        orElse: () => ReviewStatus.not_required,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'sessionId': sessionId,
      'userId': userId,
      'userNameSnapshot': userNameSnapshot,
      'userPhotoSnapshot': userPhotoSnapshot,
      'spaceId': spaceId,
      'spaceNameSnapshot': spaceNameSnapshot,
      'spaceLatitudeSnapshot': spaceLatitudeSnapshot,
      'spaceLongitudeSnapshot': spaceLongitudeSnapshot,
      'ownerId': ownerId,
      'expectedEnterTime': expectedEnterTime != null
          ? Timestamp.fromDate(expectedEnterTime!)
          : null,
      'expectedDurationMinutes': expectedDurationMinutes,
      'expectedExitTime': expectedExitTime != null
          ? Timestamp.fromDate(expectedExitTime!)
          : null,
      'punchInTime': punchInTime != null
          ? Timestamp.fromDate(punchInTime!)
          : null,
      'punchOutTime': punchOutTime != null
          ? Timestamp.fromDate(punchOutTime!)
          : null,
      'actualDurationMinutes': actualDurationMinutes,
      'billedMinutes': billedMinutes,
      'pricePerHourSnapshot': pricePerHourSnapshot,
      'amount': amount,
      'platformFee': platformFee,
      'payoutToOwner': payoutToOwner,
      'status': status.toString().split('.').last,
      'reviewStatus': reviewStatus.toString().split('.').last,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  SessionModel copyWith({
    String? sessionId,
    String? userId,
    String? userNameSnapshot,
    String? userPhotoSnapshot,
    String? spaceId,
    String? spaceNameSnapshot,
    double? spaceLatitudeSnapshot,
    double? spaceLongitudeSnapshot,
    String? ownerId,
    DateTime? expectedEnterTime,
    int? expectedDurationMinutes,
    DateTime? expectedExitTime,
    DateTime? punchInTime,
    DateTime? punchOutTime,
    int? actualDurationMinutes,
    int? billedMinutes,
    int? pricePerHourSnapshot,
    double? amount,
    double? platformFee,
    double? payoutToOwner,
    SessionStatus? status,
    ReviewStatus? reviewStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SessionModel(
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      userNameSnapshot: userNameSnapshot ?? this.userNameSnapshot,
      userPhotoSnapshot: userPhotoSnapshot ?? this.userPhotoSnapshot,
      spaceId: spaceId ?? this.spaceId,
      spaceNameSnapshot: spaceNameSnapshot ?? this.spaceNameSnapshot,
      spaceLatitudeSnapshot:
          spaceLatitudeSnapshot ?? this.spaceLatitudeSnapshot,
      spaceLongitudeSnapshot:
          spaceLongitudeSnapshot ?? this.spaceLongitudeSnapshot,
      ownerId: ownerId ?? this.ownerId,
      expectedEnterTime: expectedEnterTime ?? this.expectedEnterTime,
      expectedDurationMinutes:
          expectedDurationMinutes ?? this.expectedDurationMinutes,
      expectedExitTime: expectedExitTime ?? this.expectedExitTime,
      punchInTime: punchInTime ?? this.punchInTime,
      punchOutTime: punchOutTime ?? this.punchOutTime,
      actualDurationMinutes:
          actualDurationMinutes ?? this.actualDurationMinutes,
      billedMinutes: billedMinutes ?? this.billedMinutes,
      pricePerHourSnapshot: pricePerHourSnapshot ?? this.pricePerHourSnapshot,
      amount: amount ?? this.amount,
      platformFee: platformFee ?? this.platformFee,
      payoutToOwner: payoutToOwner ?? this.payoutToOwner,
      status: status ?? this.status,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
