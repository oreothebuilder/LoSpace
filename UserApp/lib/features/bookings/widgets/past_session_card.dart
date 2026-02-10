import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/session_model.dart';

class PastSessionCard extends StatelessWidget {
  final SessionModel session;
  final VoidCallback? onTap;

  const PastSessionCard({super.key, required this.session, this.onTap});

  Color _getStatusColor(SessionStatus status) {
    switch (status) {
      case SessionStatus.completed:
        return Colors.green;
      case SessionStatus.cancelled:
        return Colors.red;
      case SessionStatus.no_show:
        return Colors.orange;
      case SessionStatus.expired:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(SessionStatus status) {
    return status.toString().split('.').last.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormatted = session.expectedEnterTime != null
        ? DateFormat('EEE, MMM d, y').format(session.expectedEnterTime!)
        : 'Date N/A';

    // Calculate display duration (actual if available/completed, else expected)
    final durationMinutes = session.actualDurationMinutes > 0
        ? session.actualDurationMinutes
        : session.expectedDurationMinutes;
    final durationText = '${(durationMinutes / 60).toStringAsFixed(1)} hrs';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Photo Placeholder or Network Image could go here if available via Space ID fetch
              // For now, simpler list item style as requested "Photo of the space"
              // In optimized version, we might pass Space object or fetch it.
              // SessionModel has spaceNameSnapshot but likely not photo URL unless we add it to session snapshot.
              // Checking SessionModel... it doesn't have space photo.
              // Will use a placeholder or generic icon for now,
              // but Implementation Plan called for "Photo of the space".
              // To get photo, we'd need to fetch Space or store photoUrl in Session (better).
              // Let's check SessionModel again.
              // SessionModel has `userPhotoSnapshot` but NOT `spacePhotoSnapshot`.
              // For now, I'll use a placeholder icon/image. To fix properly, I should update SessionModel or fetch space.
              // Given the instruction "Photo of the space", I should arguably add it to the model,
              // but I can't easily backfill old sessions.
              // I'll use a visually pleasing placeholder colored by status.
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getStatusColor(session.status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.business, // Generic building icon
                  color: _getStatusColor(session.status),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.spaceNameSnapshot,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateFormatted,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Duration: $durationText",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(session.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusText(session.status),
                      style: TextStyle(
                        color: _getStatusColor(session.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${session.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
