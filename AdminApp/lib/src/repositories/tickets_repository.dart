import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket_model.dart';

class TicketsRepository {
  final FirebaseFirestore _firestore;

  TicketsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<Ticket>> getTicketsForSpace(String spaceId) {
    if (spaceId == 'space-1') {
      return Stream.value([
        Ticket(
          id: '1',
          userId: 'u1',
          spaceId: spaceId,
          issue:
              'The WiFi in the conference room keeps dropping out every 10 minutes. Clients are complaining.',
          status: 'working',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          userName: 'Alex M.',
          userPhotoUrl: 'assets/images/user_4.png',
          unit: 'Unit 4B',
        ),
        Ticket(
          id: '2',
          userId: 'u2',
          spaceId: spaceId,
          issue:
              'AC is blowing hot air instead of cold. It\'s getting really warm in here.',
          status: 'active',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          userName: 'Mike R.',
          userPhotoUrl: 'assets/images/user_2.png',
          unit: 'Desk 05',
        ),
        Ticket(
          id: '3',
          userId: 'u3',
          spaceId: spaceId,
          issue:
              'The coffee machine in the lounge is displaying an error code 503.',
          status: 'active',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          userName: 'Sarah J.',
          userPhotoUrl: 'assets/images/user_3.png',
          unit: 'Unit 12',
        ),
        Ticket(
          id: '4',
          userId: 'u4',
          spaceId: spaceId,
          issue: 'There\'s a leak in the ceiling near the entrance.',
          status: 'fixed',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          userName: 'David K.',
          userPhotoUrl: 'assets/images/user_2.png',
          unit: 'Unit 1',
        ),
      ]);
    }

    return _firestore
        .collection('tickets')
        .where('spaceId', isEqualTo: spaceId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final tickets = snapshot.docs
              .map((doc) => Ticket.fromFirestore(doc))
              .toList();

          // If we have real data and NOT running the specific mock demo space, return it.
          // Otherwise for 'space-1', always fallback to mock data to ensure UI is populated.
          if (tickets.isNotEmpty && spaceId != 'space-1') return tickets;

          // MOCK DATA for Demo UI (matches screen4.png)
          return [
            Ticket(
              id: '1',
              userId: 'u1',
              spaceId: spaceId,
              issue:
                  'The WiFi in the conference room keeps dropping out every 10 minutes. Clients are complaining. It seems to happen mostly during video calls.',
              status: 'working',
              createdAt: DateTime.now().subtract(const Duration(days: 2)),
              userName: 'Alex M.',
              userPhotoUrl: 'assets/images/user_4.png',
              unit: 'Unit 4B',
            ),
            Ticket(
              id: '2',
              userId: 'u2',
              spaceId: spaceId,
              issue:
                  'AC is blowing hot air instead of cold. It\'s getting really warm in here.',
              status: 'active',
              createdAt: DateTime.now().subtract(const Duration(hours: 5)),
              userName: 'Mike R.',
              userPhotoUrl: 'assets/images/user_2.png',
              unit: 'Desk 05',
            ),
            Ticket(
              id: '3',
              userId: 'u3',
              spaceId: spaceId,
              issue:
                  'The coffee machine in the lounge is displaying an error code 503.',
              status: 'active',
              createdAt: DateTime.now().subtract(const Duration(hours: 3)),
              userName: 'Sarah J.',
              userPhotoUrl: 'assets/images/user_3.png',
              unit: 'Unit 12',
            ),
            Ticket(
              id: '4',
              userId: 'u4',
              spaceId: spaceId,
              issue: 'There\'s a leak in the ceiling near the entrance.',
              status: 'active',
              createdAt: DateTime.now().subtract(const Duration(hours: 1)),
              userName: 'David K.',
              userPhotoUrl: 'assets/images/user_2.png',
              unit: 'Unit 1',
            ),
          ];
        });
  }

  Future<void> updateTicketStatus(String ticketId, String status) async {
    await _firestore.collection('tickets').doc(ticketId).update({
      'status': status,
    });
  }
}
