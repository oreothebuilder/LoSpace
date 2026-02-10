
enum BookingStatus { active, upcoming, completed, cancelled }

class Booking {
  final String id;
  final String spaceId;
  final String spaceName;
  final DateTime startTime;
  final DateTime endTime;
  final BookingStatus status;
  final String qrCodeData;

  const Booking({
    required this.id,
    required this.spaceId,
    required this.spaceName,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.qrCodeData,
  });

  // Helper to check if currently active
  bool get isActive {
    final now = DateTime.now();
    return status == BookingStatus.active &&
        now.isAfter(startTime) &&
        now.isBefore(endTime);
  }

  // Mock Active Session
  static Booking? get mockActiveBooking => Booking(
    id: 'b1',
    spaceId: '1',
    spaceName: 'Focus Pod Alpha',
    startTime: DateTime.now().subtract(const Duration(minutes: 30)),
    endTime: DateTime.now().add(const Duration(minutes: 30)),
    status: BookingStatus.active,
    qrCodeData: 'booking_b1_user_123',
  );
}
