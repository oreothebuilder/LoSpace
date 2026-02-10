import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/session_model.dart';
import '../../../theme/app_theme.dart';
import '../../scan/qr_scan_screen.dart';
import '../../session/grind_mode_screen.dart';

class ActiveSessionCard extends StatelessWidget {
  final SessionModel session;
  final VoidCallback? onDirectionsTap;

  const ActiveSessionCard({
    super.key,
    required this.session,
    this.onDirectionsTap,
  });

  Future<void> _launchMaps() async {
    if (session.spaceLatitudeSnapshot != null &&
        session.spaceLongitudeSnapshot != null) {
      final googleMapsUrl = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${session.spaceLatitudeSnapshot},${session.spaceLongitudeSnapshot}',
      );
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        // Fallback or error handling
        debugPrint('Could not launch maps');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final containerColor = isDarkMode ? const Color(0xFF191919) : Colors.white;
    final borderColor = isDarkMode
        ? AppTheme.primaryColor.withOpacity(0.6)
        : Colors.black12;
    final shadowColor = isDarkMode
        ? AppTheme.primaryColor.withOpacity(0.15)
        : Colors.black.withOpacity(0.05);
    final textColor = isDarkMode ? Colors.white : Colors.black;

    final isUpcoming = session.status == SessionStatus.upcoming;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isUpcoming ? "UPCOMING SESSION" : "ACTIVE SESSION",
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  session.spaceNameSnapshot,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_filled,
                      color: Colors.grey,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      session.expectedEnterTime != null
                          ? "${DateFormat('HH:mm').format(session.expectedEnterTime!)} Today"
                          : "Time not set",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    if (onDirectionsTap != null) {
                      onDirectionsTap!();
                    } else {
                      _launchMaps();
                    }
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions,
                        size: 16,
                        color: AppTheme.primaryColor,
                      ),
                      SizedBox(width: 4),
                      Text(
                        "Get Directions",
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Action Button (QR or Resume)
          GestureDetector(
            onTap: () {
              if (isUpcoming) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QRScanScreen(
                      sessionId: session.sessionId,
                      spaceId: session.spaceId,
                    ),
                  ),
                );
              } else {
                // Resume/Go to Grind Mode
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        GrindModeScreen(sessionId: session.sessionId),
                  ),
                );
              }
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(
                isUpcoming ? Icons.qr_code_2 : Icons.timer,
                color: Colors.black,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
