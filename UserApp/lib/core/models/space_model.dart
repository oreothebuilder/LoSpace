import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SpaceModel {
  final String spaceId;
  final String name;
  final String description;
  final String ownerId;
  final String ownerNameSnapshot;
  final List<String> photos;

  // Location
  final GeoPoint? location; // Firestore GeoPoint
  final String geohash;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String googlePlaceId;

  // Availability
  final int capacityTotal;
  final int currentlyActiveCount;
  final String openingTime;
  final String closingTime;
  final List<String> amenities;
  final List<String> rules;

  // Pricing
  final String currency;
  final int pricePerHour;
  final int minimumBookingMinutes;

  // Ratings
  final double ratingAvg;
  final int ratingCount;
  final int ratingSum;
  // Optional distribution
  final int rating1Count;
  final int rating2Count;
  final int rating3Count;
  final int rating4Count;
  final int rating5Count;

  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Helper getters
  bool get isOpen {
    // TODO: Implement time check logic if needed
    return true;
  }

  LatLng get latLng => location != null
      ? LatLng(location!.latitude, location!.longitude)
      : const LatLng(0, 0);

  // UI Helpers
  String get imageUrl =>
      photos.isNotEmpty ? photos.first : 'https://via.placeholder.com/300';
  double get rating => ratingAvg;

  const SpaceModel({
    required this.spaceId,
    required this.name,
    this.description = '',
    required this.ownerId,
    required this.ownerNameSnapshot,
    this.photos = const [],
    this.location,
    this.geohash = '',
    required this.address,
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.googlePlaceId = '',
    this.capacityTotal = 0,
    this.currentlyActiveCount = 0,
    required this.openingTime,
    required this.closingTime,
    this.amenities = const [],
    this.rules = const [],
    this.currency = 'INR',
    required this.pricePerHour,
    this.minimumBookingMinutes = 30,
    this.ratingAvg = 0.0,
    this.ratingCount = 0,
    this.ratingSum = 0,
    this.rating1Count = 0,
    this.rating2Count = 0,
    this.rating3Count = 0,
    this.rating4Count = 0,
    this.rating5Count = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory SpaceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SpaceModel(
      spaceId: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      ownerId: data['ownerId'] ?? '',
      ownerNameSnapshot: data['ownerNameSnapshot'] ?? '',
      photos: List<String>.from(data['photos'] ?? []),
      location: data['location'] as GeoPoint?,
      geohash: data['geohash'] ?? '',
      address: data['address'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      pincode: data['pincode'] ?? '',
      googlePlaceId: data['googlePlaceId'] ?? '',
      capacityTotal: data['capacityTotal'] ?? 0,
      currentlyActiveCount: data['currentlyActiveCount'] ?? 0,
      openingTime: data['openingTime'] ?? '08:00',
      closingTime: data['closingTime'] ?? '22:00',
      amenities: List<String>.from(data['amenities'] ?? []),
      rules: List<String>.from(data['rules'] ?? []),
      currency: data['currency'] ?? 'INR',
      pricePerHour: data['pricePerHour'] ?? 0,
      minimumBookingMinutes: data['minimumBookingMinutes'] ?? 30,
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: data['ratingCount'] ?? 0,
      ratingSum: data['ratingSum'] ?? 0,
      rating1Count: data['rating1Count'] ?? 0,
      rating2Count: data['rating2Count'] ?? 0,
      rating3Count: data['rating3Count'] ?? 0,
      rating4Count: data['rating4Count'] ?? 0,
      rating5Count: data['rating5Count'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'spaceId': spaceId,
      'name': name,
      'description': description,
      'ownerId': ownerId,
      'ownerNameSnapshot': ownerNameSnapshot,
      'photos': photos,
      'location': location,
      'geohash': geohash,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'googlePlaceId': googlePlaceId,
      'capacityTotal': capacityTotal,
      'currentlyActiveCount': currentlyActiveCount,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'amenities': amenities,
      'rules': rules,
      'currency': currency,
      'pricePerHour': pricePerHour,
      'minimumBookingMinutes': minimumBookingMinutes,
      'ratingAvg': ratingAvg,
      'ratingCount': ratingCount,
      'ratingSum': ratingSum,
      'rating1Count': rating1Count,
      'rating2Count': rating2Count,
      'rating3Count': rating3Count,
      'rating4Count': rating4Count,
      'rating5Count': rating5Count,
      'isActive': isActive,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
