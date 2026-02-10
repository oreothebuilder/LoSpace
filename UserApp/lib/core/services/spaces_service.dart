import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/space_model.dart';

class SpacesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<SpaceModel>> getSpaces() {
    return _firestore
        .collection('spaces')
        .where(
          'isActive',
          isEqualTo: true,
        ) // Only show active spaces (was isLive)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => SpaceModel.fromFirestore(doc))
              .toList();
        });
  }

  // Helper to calculate distance (placeholder for now)
  // In a real app, you'd use Geolocator distanceBetween
}
