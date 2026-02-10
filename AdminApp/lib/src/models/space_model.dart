import 'package:cloud_firestore/cloud_firestore.dart';

class Space {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double rating;
  final String distance;
  final String address;
  final int seatsAvailable;
  final int pricePerHour;
  final String imageUrl;
  final String type;
  final List<String> amenities;
  final bool isLive;
  final int totalCapacity;
  final int filledSeats;
  final String description; // For 'About this space'
  final String subtitle; // For "Creative Hub x Tech City Center"
  final bool isOpen; // For "Open Now"

  Space({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.distance,
    required this.address,
    required this.seatsAvailable,
    required this.pricePerHour,
    required this.imageUrl,
    required this.type,
    required this.amenities,
    this.isLive = false,
    this.totalCapacity = 0,
    this.filledSeats = 0,
    this.description = '',
    this.subtitle = '',
    this.isOpen = true,
  });

  factory Space.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Space(
      id: doc.id,
      name: data['name'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      distance: data['distance'] ?? '',
      address: data['address'] ?? '',
      seatsAvailable: data['seatsAvailable'] ?? 0,
      pricePerHour: data['pricePerHour'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      type: data['type'] ?? 'Café',
      amenities: List<String>.from(data['amenities'] ?? []),
      isLive: data['isLive'] ?? false,
      totalCapacity: data['totalCapacity'] ?? 20,
      filledSeats: data['filledSeats'] ?? 0,
      description:
          data['description'] ??
          'A modern open-plan office space located in the heart of the city.',
      subtitle: data['subtitle'] ?? 'Co-working Space',
      isOpen: data['isOpen'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'distance': distance,
      'address': address,
      'seatsAvailable': seatsAvailable,
      'pricePerHour': pricePerHour,
      'imageUrl': imageUrl,
      'type': type,
      'amenities': amenities,
      'isLive': isLive,
      'totalCapacity': totalCapacity,
      'filledSeats': filledSeats,
      'description': description,
      'subtitle': subtitle,
      'isOpen': isOpen,
    };
  }
}
