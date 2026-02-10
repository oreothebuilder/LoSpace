import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/space_model.dart';
import '../models/user_model.dart';

class SpacesRepository {
  final FirebaseFirestore _firestore;

  SpacesRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<Space?> getSpaceStream(String spaceId) {
    if (spaceId.isEmpty) return Stream.value(null);
    return _firestore.collection('spaces').doc(spaceId).snapshots().map((doc) {
      if (doc.exists) {
        return Space.fromFirestore(doc);
      }
      return null;
    });
  }

  Stream<List<Space>> getSpacesForOwner(String ownerId) {
    if (ownerId.isEmpty) return Stream.value([]);
    return _firestore
        .collection('spaces')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => Space.fromFirestore(doc)).toList();
        });
  }

  Future<String> createSpace(Space space, String ownerId) async {
    final docRef = _firestore.collection('spaces').doc(); // Auto-ID
    // Determine the map to save. Ensure ownerId is included if your model doesn't have it,
    // or wrap the model toMap() with extra fields.
    // Ideally, Space model should have ownerId, but we can add it here.
    final data = space.toMap();
    data['ownerId'] = ownerId;
    data['filledSeats'] = 0; // Default
    data['isLive'] = false; // Default off
    data['rating'] = 0.0; // Default

    // We also need to ensure the ID in the model matches the doc ID if we want consistency,
    // but the model's 'id' field is usually ignored during creation or set to empty.

    await docRef.set(data);
    return docRef.id;
  }

  Future<void> updateSpace(Space space) async {
    await _firestore.collection('spaces').doc(space.id).update(space.toMap());
  }

  Future<void> toggleLiveStatus(String spaceId, bool isLive) async {
    await _firestore.collection('spaces').doc(spaceId).update({
      'isLive': isLive,
    });
  }

  // Fetch users currently in the space (mocked logic or based on active bookings/check-ins)
  Stream<List<AppUser>> getUsersInSpace(String spaceId) {
    // In a real app, this might query users where currentSpaceId == spaceId
    // For now, let's assume we can query the 'users' collection
    return _firestore
        .collection('users')
        .where('currentSpaceId', isEqualTo: spaceId)
        .snapshots()
        .map((snapshot) {
          final users = snapshot.docs
              .map((doc) => AppUser.fromFirestore(doc))
              .toList();
          if (users.isNotEmpty) return users;

          // Mock Users for Demo
          return [
            AppUser(
              id: '1',
              name: 'Sarah Jenkins',
              email: 'Checked in 10:42 AM',
              photoUrl: 'assets/images/user_1.png',
              currentSpaceId: spaceId,
            ),
            AppUser(
              id: '2',
              name: 'Michael Chen',
              email: 'Checked in 09:15 AM',
              photoUrl: 'assets/images/user_2.png',
              currentSpaceId: spaceId,
            ),
            AppUser(
              id: '3',
              name: 'Amara Okafor',
              email: 'Leaving soon',
              photoUrl: 'assets/images/user_3.png',
              currentSpaceId: spaceId,
            ),
            AppUser(
              id: '4',
              name: 'David Kim',
              email: 'Checked in 11:30 AM',
              photoUrl: 'assets/images/user_4.png',
              currentSpaceId: spaceId,
            ),
          ];
        });
  }
}
