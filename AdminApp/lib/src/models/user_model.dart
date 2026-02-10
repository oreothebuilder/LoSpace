import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String photoUrl;
  final String currentSpaceId; // ID of the space they are currently in, if any

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.photoUrl,
    this.currentSpaceId = '',
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      name: data['name'] ?? 'Unknown User',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'] ?? 'https://via.placeholder.com/150',
      currentSpaceId: data['currentSpaceId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'currentSpaceId': currentSpaceId,
    };
  }
}
