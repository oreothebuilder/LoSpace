import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/space_model.dart';
import '../../repositories/spaces_repository.dart';
import '../../core/theme.dart';

class ProfileScreen extends StatefulWidget {
  final String spaceId;

  const ProfileScreen({super.key, required this.spaceId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final spacesRepo = Provider.of<SpacesRepository>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.black,
      body: StreamBuilder<Space?>(
        stream: spacesRepo.getSpaceStream(widget.spaceId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text(
                'Space not found',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final space = snapshot.data!;
          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  _buildSliverAppBar(context, space),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderSection(space),
                          const SizedBox(height: 24),
                          _buildActionButtons(),
                          const SizedBox(height: 32),
                          _buildSectionHeader(
                            'About this space',
                            'Edit',
                            () {},
                          ),
                          const SizedBox(height: 8),
                          Text(
                            space.description,
                            style: TextStyle(
                              color: Colors.grey[400],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 32),
                          _buildSectionHeader('Amenities', 'Manage', () {}),
                          const SizedBox(height: 12),
                          _buildAmenitiesGrid(space.amenities),
                          const SizedBox(height: 32),
                          _buildSectionHeader('Location', 'Edit', () {}),
                          const SizedBox(height: 8),
                          _buildLocationSection(space),
                          const SizedBox(height: 32),
                          const Text(
                            'Reviews & Ratings',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildReviewsSummary(space),
                          const SizedBox(height: 24),
                          _buildIndividualReview(
                            'Alex M.',
                            '2 days ago',
                            5,
                            'Amazing space! The internet is super fast and the coffee is great. Highly recommended for remote workers.',
                            'assets/images/user_4.png',
                          ),
                          const SizedBox(height: 16),
                          _buildIndividualReview(
                            'Sarah K.',
                            '1 week ago',
                            4,
                            'Good location, but the meeting rooms were a bit cold. Otherwise a solid experience.',
                            'assets/images/user_1.png',
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: TextButton(
                              onPressed: () {},
                              child: Text(
                                'View all 124 reviews',
                                style: TextStyle(color: Colors.grey[500]),
                              ),
                            ),
                          ),
                          const SizedBox(height: 80), // Space for bottom button
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, Space space) {
    return SliverAppBar(
      expandedHeight: 250.0,
      backgroundColor: Colors.black,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(
          context,
        ).pop(), // Won't do much in main tab, but good for nav
      ),
      actions: [
        Center(
          child: Text(
            "My Space",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(width: 48), // Balance leading
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              space.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: Colors.grey[900]),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black54,
                    Colors.transparent,
                    Colors.black.withOpacity(0.8),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: SafeArea(
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.edit, color: Colors.white, size: 20),
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDot(true),
                  const SizedBox(width: 4),
                  _buildDot(false),
                  const SizedBox(width: 4),
                  _buildDot(false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryColor : Colors.white24,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildHeaderSection(Space space) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                space.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Icon(Icons.edit_square, color: AppTheme.primaryColor, size: 24),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          space.subtitle,
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2E),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: AppTheme.primaryColor,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${space.rating}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(124 reviews)',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const SizedBox(width: 8),
            const Text('•', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(width: 8),
            Text(
              space.isOpen ? 'Open Now' : 'Closed',
              style: TextStyle(
                color: space.isOpen ? AppTheme.primaryColor : Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(Icons.remove_red_eye_outlined, 'Preview'),
        ),
        const SizedBox(width: 16),
        Expanded(child: _buildActionButton(Icons.share_outlined, 'Share')),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String action,
    VoidCallback onAction,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        GestureDetector(
          onTap: onAction,
          child: Text(
            action,
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmenitiesGrid(List<String> amenities) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: amenities.map((amenity) {
        IconData icon = Icons.check_circle_outline;
        if (amenity.contains('Wifi')) icon = Icons.wifi;
        if (amenity.contains('Coffee')) icon = Icons.coffee;
        if (amenity.contains('Meeting')) icon = Icons.meeting_room;
        if (amenity.contains('Print')) icon = Icons.print;
        if (amenity.contains('Clock') || amenity.contains('24/7')) {
          icon = Icons.access_time;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 16),
              const SizedBox(width: 8),
              Text(
                amenity,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLocationSection(Space space) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.location_on,
              color: AppTheme.primaryColor,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(space.address, style: const TextStyle(color: Colors.white)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            image: const DecorationImage(
              image: NetworkImage(
                'https://via.placeholder.com/600x300/2a2a2a/111111?text=Map+View',
              ), // Placeholder map
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: Icon(
              Icons.location_on,
              color: AppTheme.primaryColor,
              size: 40,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSummary(Space space) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                '${space.rating}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) =>
                      Icon(Icons.star, color: AppTheme.primaryColor, size: 12),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '124 reviews',
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              children: [
                _buildRatingBar(5, 0.8),
                _buildRatingBar(4, 0.15),
                _buildRatingBar(3, 0.05),
                _buildRatingBar(2, 0.0),
                _buildRatingBar(1, 0.0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(int star, double pct) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(
            '$star',
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: Colors.grey[800],
                valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(pct * 100).toInt()}%',
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      ),
    );
  }

  ImageProvider _getImageProvider(String url) {
    if (url.startsWith('assets/')) {
      return AssetImage(url);
    }
    return NetworkImage(url);
  }

  Widget _buildIndividualReview(
    String name,
    String timeAgo,
    int rating,
    String text,
    String photoUrl,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: _getImageProvider(photoUrl),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  timeAgo,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  Icons.star,
                  color: i < rating ? AppTheme.primaryColor : Colors.grey[800],
                  size: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: TextStyle(color: Colors.grey[300], fontSize: 13, height: 1.4),
        ),
      ],
    );
  }
} // End of class
