import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/session_model.dart';
import '../models/space_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new booking (upcoming session)
  Future<SessionModel> createBooking({
    required String userId,
    required String userName,
    required String userPhoto,
    required SpaceModel space,
    required int durationHours,
    required double amount,
  }) async {
    final now = DateTime.now();
    final expectedExitTime = now.add(Duration(hours: durationHours));

    final session = SessionModel(
      sessionId: '', // Will be set by Firestore
      userId: userId,
      userNameSnapshot: userName,
      userPhotoSnapshot: userPhoto,
      spaceId: space.spaceId,
      spaceNameSnapshot: space.name,
      spaceLatitudeSnapshot: space.location?.latitude,
      spaceLongitudeSnapshot: space.location?.longitude,
      ownerId: space.ownerId,
      expectedEnterTime: now,
      expectedDurationMinutes: durationHours * 60,
      expectedExitTime: expectedExitTime,
      amount: amount,
      pricePerHourSnapshot: space.pricePerHour,
      status: SessionStatus.upcoming,
      reviewStatus: ReviewStatus.not_required,
      createdAt: now,
      updatedAt: now,
    );

    final docRef = await _firestore
        .collection('sessions')
        .add(session.toFirestore());

    // Return session with new ID
    return SessionModel(
      sessionId: docRef.id,
      userId: userId,
      userNameSnapshot: userName,
      userPhotoSnapshot: userPhoto,
      spaceId: space.spaceId,
      spaceNameSnapshot: space.name,
      spaceLatitudeSnapshot: space.location?.latitude,
      spaceLongitudeSnapshot: space.location?.longitude,
      ownerId: space.ownerId,
      expectedEnterTime: now,
      expectedDurationMinutes: durationHours * 60,
      expectedExitTime: expectedExitTime,
      amount: amount,
      pricePerHourSnapshot: space.pricePerHour,
      status: SessionStatus.upcoming,
      reviewStatus: ReviewStatus.not_required,
      createdAt: now,
      updatedAt: now,
    );
  }

  // Activate session via QR Code
  Future<void> activateSession(String sessionId) async {
    await _firestore.collection('sessions').doc(sessionId).update({
      'status': SessionStatus.active.toString().split('.').last,
      'punchInTime': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // End session
  Future<void> endSession(String sessionId) async {
    // Fetch punchInTime to calculate actual duration
    final doc = await _firestore.collection('sessions').doc(sessionId).get();
    final data = doc.data();
    DateTime? punchInTime;
    if (data != null && data['punchInTime'] != null) {
      punchInTime = (data['punchInTime'] as Timestamp).toDate();
    }

    int actualDurationMinutes = 0;
    if (punchInTime != null) {
      actualDurationMinutes = DateTime.now().difference(punchInTime).inMinutes;
    }

    await _firestore.collection('sessions').doc(sessionId).update({
      'status': SessionStatus.completed.toString().split('.').last,
      'punchOutTime': FieldValue.serverTimestamp(),
      'actualDurationMinutes': actualDurationMinutes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Extend session duration
  Future<void> extendSession(
    String sessionId,
    int additionalMinutes,
    double cost,
  ) async {
    final docRef = _firestore.collection('sessions').doc(sessionId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw Exception("Session not found!");
      }

      final data = snapshot.data() as Map<String, dynamic>;
      final currentExitTime = (data['expectedExitTime'] as Timestamp).toDate();
      final newExitTime = currentExitTime.add(
        Duration(minutes: additionalMinutes),
      );
      final currentAmount = (data['amount'] as num?)?.toDouble() ?? 0.0;

      transaction.update(docRef, {
        'expectedExitTime': Timestamp.fromDate(newExitTime),
        'expectedDurationMinutes': FieldValue.increment(additionalMinutes),
        'amount': currentAmount + cost,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Monitor active session for User
  Stream<SessionModel?> getActiveOrUpcomingSession(String userId) {
    return _firestore
        .collection('sessions')
        .where('userId', isEqualTo: userId)
        .where('status', whereIn: ['upcoming', 'active'])
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;

          final sessions = snapshot.docs
              .map((doc) => SessionModel.fromFirestore(doc))
              .where((s) {
                // Filter out stale sessions
                if (s.status == SessionStatus.upcoming &&
                    s.expectedExitTime != null &&
                    s.expectedExitTime!.isBefore(DateTime.now())) {
                  return false;
                }
                return true;
              })
              .toList();

          if (sessions.isEmpty) return null;

          // Client-side sort by createdAt descending
          sessions.sort((a, b) {
            final aTime = a.createdAt ?? DateTime(0);
            final bTime = b.createdAt ?? DateTime(0);
            return bTime.compareTo(aTime);
          });

          return sessions.first;
        })
        .map((session) {
          if (session == null) return null;
          // If active but no punchInTime, treat as upcoming
          if (session.status == SessionStatus.active &&
              session.punchInTime == null) {
            return session.copyWith(status: SessionStatus.upcoming);
          }
          return session;
        });
  }

  // Get Upcoming/Active Sessions
  Stream<List<SessionModel>> getUpcomingSessions(String userId) {
    return _firestore
        .collection('sessions')
        .where('userId', isEqualTo: userId)
        .where('status', whereIn: ['upcoming', 'active'])
        .snapshots()
        .map((snapshot) {
          final sessions = snapshot.docs
              .map((doc) => SessionModel.fromFirestore(doc))
              .where((s) {
                if (s.status == SessionStatus.upcoming &&
                    s.expectedExitTime != null &&
                    s.expectedExitTime!.isBefore(DateTime.now())) {
                  return false;
                }
                return true;
              })
              .toList();

          // Sort by earliest start time first for upcoming
          sessions.sort((a, b) {
            final aTime = a.expectedEnterTime ?? DateTime(2100);
            final bTime = b.expectedEnterTime ?? DateTime(2100);
            return aTime.compareTo(bTime);
          });

          // If active but no punchInTime, treat as upcoming
          return sessions.map((session) {
            if (session.status == SessionStatus.active &&
                session.punchInTime == null) {
              return session.copyWith(status: SessionStatus.upcoming);
            }
            return session;
          }).toList();
        });
  }

  // Get Past/Cancelled Sessions
  Stream<List<SessionModel>> getPastSessions(String userId) {
    return _firestore
        .collection('sessions')
        .where('userId', isEqualTo: userId)
        .where(
          'status',
          whereIn: ['completed', 'cancelled', 'no_show', 'expired'],
        )
        .snapshots()
        .map((snapshot) {
          final sessions = snapshot.docs
              .map((doc) => SessionModel.fromFirestore(doc))
              .toList();

          // Sort by latest completed time first
          sessions.sort((a, b) {
            final aTime = a.updatedAt ?? DateTime(0);
            final bTime = b.updatedAt ?? DateTime(0);
            return bTime.compareTo(aTime);
          });

          return sessions;
        });
  }
}
