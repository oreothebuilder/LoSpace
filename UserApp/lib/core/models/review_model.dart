import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String reviewId;
  final String userId;
  final String userNameSnapshot;
  final String userPhotoSnapshot;
  final String spaceId;
  final int rating;
  final String review;
  final List<String> images;
  final bool isVerifiedVisit;
  final String sessionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isHidden;

  const ReviewModel({
    required this.reviewId,
    required this.userId,
    required this.userNameSnapshot,
    required this.userPhotoSnapshot,
    required this.spaceId,
    required this.rating,
    required this.review,
    this.images = const [],
    this.isVerifiedVisit = false,
    this.sessionId = '',
    this.createdAt,
    this.updatedAt,
    this.isHidden = false,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      reviewId: doc.id,
      userId: data['userId'] ?? '',
      userNameSnapshot: data['userNameSnapshot'] ?? '',
      userPhotoSnapshot: data['userPhotoSnapshot'] ?? '',
      spaceId: data['spaceId'] ?? '',
      rating: data['rating'] ?? 0,
      review: data['review'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      isVerifiedVisit: data['isVerifiedVisit'] ?? false,
      sessionId: data['sessionId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      isHidden: data['isHidden'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'reviewId': reviewId,
      'userId': userId,
      'userNameSnapshot': userNameSnapshot,
      'userPhotoSnapshot': userPhotoSnapshot,
      'spaceId': spaceId,
      'rating': rating,
      'review': review,
      'images': images,
      'isVerifiedVisit': isVerifiedVisit,
      'sessionId': sessionId,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'isHidden': isHidden,
    };
  }
}
