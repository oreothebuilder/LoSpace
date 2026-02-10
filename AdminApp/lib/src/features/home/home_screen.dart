import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/space_model.dart';
import '../../models/user_model.dart';
import '../../repositories/spaces_repository.dart';
import '../../core/theme.dart';

class HomeScreen extends StatelessWidget {
  final String spaceId;

  const HomeScreen({super.key, required this.spaceId});

  @override
  Widget build(BuildContext context) {
    final spacesRepo = Provider.of<SpacesRepository>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.black, // Ensure pure black background
      body: StreamBuilder<Space?>(
        stream: spacesRepo.getSpaceStream(spaceId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final space = snapshot.data;

          if (space == null) {
            return const Center(child: Text('Space not found'));
          }

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              children: [
                // 1. Custom Header
                _buildHeader(space),
                const SizedBox(height: 24),

                // 2. Space Status Card
                _buildSpaceStatusCard(context, space, spacesRepo),
                const SizedBox(height: 32),

                // 3. Capacity Section
                _buildCapacitySection(space),
                const SizedBox(height: 24),

                // 4. Stats Row
                _buildStatsRow(),
                const SizedBox(height: 32),

                // 5. Who's Here Header & List
                _buildUsersHeader(space),
                const SizedBox(height: 16),
                _buildUserList(context, spacesRepo),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(Space space) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OWNER DASHBOARD',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              space.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.cardColor, // Dark box for settings
            borderRadius: BorderRadius.circular(50),
          ),
          child: const Icon(Icons.settings, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildSpaceStatusCard(
    BuildContext context,
    Space space,
    SpacesRepository repo,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2613), // Very dark green/grey mix from image
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Space Status',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Transform.scale(
                scale: 1.2,
                child: Switch(
                  value: space.isLive,
                  activeThumbColor: Colors.black,
                  activeTrackColor: AppTheme.primaryColor,
                  inactiveThumbColor: Colors.grey,
                  inactiveTrackColor: Colors.grey[800],
                  onChanged: (val) {
                    repo.toggleLiveStatus(space.id, val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: space.isLive ? AppTheme.primaryColor : Colors.grey,
                  shape: BoxShape.circle,
                  boxShadow: space.isLive
                      ? [
                          const BoxShadow(
                            color: AppTheme.primaryColor,
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : [],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                space.isLive
                    ? 'YOU ARE CURRENTLY LIVE'
                    : 'YOU ARE CURRENTLY OFFLINE',
                style: TextStyle(
                  color: space.isLive ? AppTheme.primaryColor : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            space.isLive
                ? 'While live, your space is visible to nearby users. Toggle off to stop new check-ins.'
                : 'Your space is hidden. Toggle on to allow users to see and check in to your space.',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapacitySection(Space space) {
    final double percentage = space.totalCapacity > 0
        ? (space.filledSeats / space.totalCapacity).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Capacity',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'Based on active check-ins',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${space.filledSeats}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: ' / ${space.totalCapacity} Seats',
                    style: TextStyle(color: Colors.grey[500], fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 16, // Thicker bar
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[900],
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'CHECK-INS TODAY',
            value: '12',
            icon: Icons.person_add_alt_1,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'PENDING',
            value: '3',
            icon: Icons.hourglass_top,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersHeader(Space space) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Who's Here (${space.filledSeats})",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'View All',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  ImageProvider _getImageProvider(String url) {
    if (url.startsWith('assets/')) {
      return AssetImage(url);
    }
    return NetworkImage(url);
  }

  Widget _buildUserList(BuildContext context, SpacesRepository repo) {
    return StreamBuilder<List<AppUser>>(
      stream: repo.getUsersInSpace(spaceId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'No active check-ins.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final users = snapshot.data!;
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundImage: _getImageProvider(user.photoUrl),
                  backgroundColor: Colors.grey[800],
                ),
                title: Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00AA88), // Teal-ish green for status
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Checked in 10:42 AM', // Placeholder timestamp
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.more_vert, color: Colors.grey),
              ),
            );
          },
        );
      },
    );
  }
}
