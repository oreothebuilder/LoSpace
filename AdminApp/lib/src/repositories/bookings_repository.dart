import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingsRepository {
  final FirebaseFirestore _firestore;

  BookingsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<Booking>> getBookingsForSpace(String spaceId) {
    if (spaceId == 'space-1') {
      return Stream.value([
        Booking(
          id: '1',
          userId: 'u1',
          spaceId: spaceId,
          startTime: DateTime.now().add(const Duration(days: 2)), // Upcoming
          endTime: DateTime.now().add(const Duration(days: 2, hours: 4)),
          status: 'confirmed',
          totalPrice: 120.00,
          userName: 'Sarah Jenkins',
          userPhotoUrl: 'assets/images/user_1.png',
          rating: 4.9,
          roomName: 'Downtown Loft Studio A',
        ),
        Booking(
          id: '2',
          userId: 'u2',
          spaceId: spaceId,
          startTime: DateTime.now().subtract(
            const Duration(hours: 2),
          ), // Active? or Past?
          endTime: DateTime.now().add(const Duration(hours: 1)), // Active now
          status: 'active',
          totalPrice: 200.00,
          userName: 'Michael Chen',
          userPhotoUrl: 'assets/images/user_2.png',
          rating: 5.0,
          roomName: 'Creative Corner Room B',
        ),
        Booking(
          id: '3',
          userId: 'u3',
          spaceId: spaceId,
          startTime: DateTime.now().subtract(const Duration(days: 5)),
          endTime: DateTime.now().subtract(const Duration(days: 5, hours: 2)),
          status: 'confirmed', // Past because of time
          totalPrice: 85.00,
          userName: 'Jessica Lee',
          userPhotoUrl: 'assets/images/user_3.png',
          rating: 4.8,
          roomName: 'Podcast Studio A',
        ),
        Booking(
          id: '4',
          userId: 'u4',
          spaceId: spaceId,
          startTime: DateTime.now().add(const Duration(days: 10)),
          endTime: DateTime.now().add(const Duration(days: 10, hours: 2)),
          status: 'canceled',
          totalPrice: 0.00,
          userName: 'Alex Morgan',
          userPhotoUrl: 'assets/images/user_4.png',
          rating: 4.5,
          roomName: 'Main Conference Hall',
        ),
      ]);
    }

    return _firestore
        .collection('bookings')
        .where('spaceId', isEqualTo: spaceId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => Booking.fromFirestore(doc))
              .toList();

          // If we have real data and NOT running the specific mock demo space, return it.
          // Otherwise for 'space-1', always fallback to mock data to ensure UI is populated.
          if (bookings.isNotEmpty && spaceId != 'space-1') return bookings;

          // MOCK DATA for Demo UI (matches screen1.png)
          return [
            Booking(
              id: '1',
              userId: 'u1',
              spaceId: spaceId,
              startTime: DateTime(2023, 10, 24, 10, 0),
              endTime: DateTime(2023, 10, 24, 14, 0),
              status: 'confirmed',
              totalPrice: 120.00,
              userName: 'Sarah Jenkins',
              userPhotoUrl: 'assets/images/user_1.png',
              rating: 4.9,
              roomName: 'Downtown Loft Studio A',
            ),
            Booking(
              id: '2',
              userId: 'u2',
              spaceId: spaceId,
              startTime: DateTime(2023, 10, 25, 14, 0),
              endTime: DateTime(2023, 10, 25, 18, 0),
              status: 'pending',
              totalPrice: 200.00,
              userName: 'Michael Chen',
              userPhotoUrl: 'assets/images/user_2.png',
              rating: 5.0,
              roomName: 'Creative Corner Room B',
            ),
            Booking(
              id: '3',
              userId: 'u3',
              spaceId: spaceId,
              startTime: DateTime(2023, 11, 2, 9, 0),
              endTime: DateTime(2023, 11, 2, 11, 0),
              status: 'confirmed',
              totalPrice: 85.00,
              userName: 'Jessica Lee',
              userPhotoUrl: 'assets/images/user_3.png',
              rating: 4.8,
              roomName: 'Podcast Studio A',
            ),
            Booking(
              id: '4',
              userId: 'u4',
              spaceId: spaceId,
              startTime: DateTime(2023, 11, 5, 10, 0),
              endTime: DateTime(2023, 11, 5, 12, 0),
              status: 'canceled',
              totalPrice: 0.00,
              userName: 'Alex Morgan',
              userPhotoUrl: 'assets/images/user_4.png',
              rating: 4.5,
              roomName: 'Main Conference Hall',
            ),
          ];
        });
  }
}
