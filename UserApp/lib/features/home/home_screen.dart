import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:convert';

import '../../../core/services/auth_service.dart';
import '../../../core/services/spaces_service.dart';
import '../../../core/services/booking_service.dart';
import '../../../core/models/space_model.dart';
import '../../../core/models/session_model.dart';
import '../../../core/providers/user_provider.dart';

import 'widgets/home_header.dart';
import 'widgets/search_bar_widget.dart';
import 'widgets/space_card.dart';
import 'widgets/active_session_card.dart';

import '../bookings/bookings_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/profile_screen.dart';
import '../space/space_details_screen.dart';
import '../chatbot/presentation/chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Google Map Controller
  late GoogleMapController _mapController;
  final AuthService _authService = AuthService();
  final SpacesService _spacesService = SpacesService();
  final BookingService _bookingService = BookingService();

  // State
  int _selectedIndex = 0;
  // final Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  BitmapDescriptor? _customIcon;
  late final PolylinePoints _polylinePoints;
  // Using the key from AndroidManifest for now. Ideally this should be in env or config.
  static const String _googleMapsApiKey =
      "AIzaSyCRQUuHHMGFEo--bf6ccJlsUvFLYPeMkO0";

  @override
  void initState() {
    super.initState();
    _polylinePoints = PolylinePoints(apiKey: _googleMapsApiKey);

    // Fetch user profile on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchUserProfile();
    });
  }

  Future<void> _focusOnSpace(SessionModel session) async {
    if (session.spaceLatitudeSnapshot != null &&
        session.spaceLongitudeSnapshot != null) {
      debugPrint("Focusing on space: ${session.spaceNameSnapshot}");
      final double destLat = session.spaceLatitudeSnapshot!;
      final double destLng = session.spaceLongitudeSnapshot!;
      final LatLng destination = LatLng(destLat, destLng);

      // Get current location strictly for routing
      Position? position;
      try {
        debugPrint("Getting current position for routing...");
        position = await Geolocator.getCurrentPosition();
        debugPrint("Current position: $position");
      } catch (e) {
        debugPrint("Error getting location: $e");
      }

      if (position != null) {
        final PointLatLng originPoint = PointLatLng(
          position.latitude,
          position.longitude,
        );
        final PointLatLng destPoint = PointLatLng(destLat, destLng);

        // DEBUG: RAW HTTP CHECK
        try {
          debugPrint("--- DEBUGGING DIRECTIONS API ---");
          final String debugUrl =
              "https://maps.googleapis.com/maps/api/directions/json?origin=${originPoint.latitude},${originPoint.longitude}&destination=${destPoint.latitude},${destPoint.longitude}&mode=driving&key=$_googleMapsApiKey";
          // Mask key in logs just in case, but keep enough to verify
          debugPrint("Request URL: $debugUrl");

          final HttpClient client = HttpClient();
          final HttpClientRequest request = await client.getUrl(
            Uri.parse(debugUrl),
          );
          final HttpClientResponse response = await request.close();
          final String responseBody = await response
              .transform(utf8.decoder)
              .join();
          debugPrint("RESPONSE STATUS: ${response.statusCode}");
          debugPrint("RESPONSE BODY: $responseBody");
          debugPrint("--------------------------------");
        } catch (e) {
          debugPrint("DEBUG ERROR: $e");
        }
        // END DEBUG

        try {
          debugPrint("Fetching route from $originPoint to $destPoint");
          PolylineResult result = await _polylinePoints
              .getRouteBetweenCoordinates(
                request: PolylineRequest(
                  origin: originPoint,
                  destination: destPoint,
                  mode: TravelMode.driving,
                ),
              );

          debugPrint("Polyline result status: ${result.status}");
          if (result.status == 'OK' && result.points.isNotEmpty) {
            debugPrint("Found ${result.points.length} points");
            List<LatLng> polylineCoordinates = [];
            for (var point in result.points) {
              polylineCoordinates.add(LatLng(point.latitude, point.longitude));
            }

            // Create Polyline
            final Polyline polyline = Polyline(
              polylineId: const PolylineId("route_to_space"),
              color: const Color(0xFFBCFF00), // Primary Color
              width: 5,
              points: polylineCoordinates,
            );

            setState(() {
              _polylines = {polyline};
            });

            // Fit bounds
            LatLngBounds bounds = _getBounds(polylineCoordinates);
            _mapController.animateCamera(
              CameraUpdate.newLatLngBounds(bounds, 50),
            );
          } else {
            debugPrint("Polyline error: ${result.errorMessage}");
            _moveCameraToDest(destination);

            String errorMsg =
                result.errorMessage ?? "Route not found (${result.status})";
            if (errorMsg.contains("CORS")) {
              errorMsg = "Routing blocked by browser (CORS). Try on Mobile.";
            }

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(errorMsg)));
          }
        } catch (e) {
          debugPrint("Polyline exception: $e");
          _moveCameraToDest(destination);
        }
      } else {
        debugPrint("Position was null");
        _moveCameraToDest(destination);
      }

      // Optionally show a snackbar or some feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Showing route to ${session.spaceNameSnapshot}"),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location data not available for this session"),
        ),
      );
    }
  }

  void _moveCameraToDest(LatLng dest) {
    _mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: dest, zoom: 18, tilt: 45),
      ),
    );
  }

  LatLngBounds _getBounds(List<LatLng> points) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  // Custom Dark Map Style
  final String _darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#212121"
      }
    ]
  },
  {
    "elementType": "labels.icon",
    "stylers": [
      {
        "visibility": "off"
      }
    ]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#757575"
      }
    ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [
      {
        "color": "#212121"
      }
    ]
  },
  {
    "featureType": "administrative",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#757575"
      }
    ]
  },
  {
    "featureType": "administrative.country",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#9e9e9e"
      }
    ]
  },
  {
    "featureType": "administrative.land_parcel",
    "stylers": [
      {
        "visibility": "off"
      }
    ]
  },
  {
    "featureType": "administrative.locality",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#bdbdbd"
      }
    ]
  },
  {
    "featureType": "poi",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#757575"
      }
    ]
  },
  {
    "featureType": "poi.park",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#181818"
      }
    ]
  },
  {
    "featureType": "poi.park",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#616161"
      }
    ]
  },
  {
    "featureType": "poi.park",
    "elementType": "labels.text.stroke",
    "stylers": [
      {
        "color": "#1b1b1b"
      }
    ]
  },
  {
    "featureType": "road",
    "elementType": "geometry.fill",
    "stylers": [
      {
        "color": "#2c2c2c"
      }
    ]
  },
  {
    "featureType": "road",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#8a8a8a"
      }
    ]
  },
  {
    "featureType": "road.arterial",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#373737"
      }
    ]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#3c3c3c"
      }
    ]
  },
  {
    "featureType": "road.highway.controlled_access",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#4e4e4e"
      }
    ]
  },
  {
    "featureType": "road.local",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#616161"
      }
    ]
  },
  {
    "featureType": "transit",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#757575"
      }
    ]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#000000"
      }
    ]
  },
  {
    "featureType": "water",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#3d3d3d"
      }
    ]
  }
]
  ''';

  @override
  Widget build(BuildContext context) {
    // Get user name or default
    final userProvider = Provider.of<UserProvider>(context);
    final userModel = userProvider.user;
    final userName = userModel?.name.split(' ').first ?? "Alex";
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: _buildBody(userName, userModel?.userId),
      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          debugPrint("BottomNav tapped index: $index");
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        selectedItemColor: const Color(0xFFBCFF00), // Primary
        unselectedItemColor: isDarkMode ? Colors.grey : Colors.grey[600],
        type: BottomNavigationBarType.fixed, // Ensure icons don't shift
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatbotScreen()),
          );
        },
        backgroundColor: const Color(0xFFBCFF00),
        child: const Icon(Icons.chat_bubble_outline, color: Colors.black),
      ),
    );
  }

  Widget _buildBody(String userName, String? userId) {
    debugPrint("Building body for index: $_selectedIndex");

    switch (_selectedIndex) {
      case 0:
        return _buildHomeContent(userName, userId);
      case 1:
        return BookingsScreen();
      case 2:
        return const SettingsScreen();
      case 3:
        debugPrint("Returning ProfileScreen");
        return const ProfileScreen();
      default:
        return _buildHomeContent(userName, userId);
    }
  }

  Widget _buildHomeContent(String userName, String? userId) {
    // Dynamic Padding Calculation
    final double screenHeight = MediaQuery.of(context).size.height;
    final double topPadding =
        MediaQuery.of(context).padding.top +
        130; // Status bar + Header + Search
    final double bottomPadding =
        screenHeight * 0.25; // Space for collapsed bottom sheet

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<List<SpaceModel>>(
      stream: _spacesService.getSpaces(),
      builder: (context, snapshot) {
        final spaces = snapshot.data ?? [];

        // Build markers locally without setState side-effects
        final Set<Marker> markers = spaces.map((space) {
          return Marker(
            markerId: MarkerId(space.spaceId),
            position: space.latLng,
            icon:
                _customIcon ??
                BitmapDescriptor.defaultMarker, // Use custom or default
            infoWindow: InfoWindow(
              title: "${space.currency} ${space.pricePerHour}/hr",
              snippet: space.name,
              onTap: () {
                // Navigate to Space Profile on InfoWindow tap
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SpaceDetailsScreen(space: space),
                  ),
                );
              },
            ),
          );
        }).toSet();

        return Stack(
          children: [
            // 1. Google Map Background
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(
                  26.9124,
                  75.7873,
                ), // Default to Jaipur as per Admin App
                zoom: 12,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                if (isDarkMode) {
                  _mapController.setMapStyle(_darkMapStyle);
                } else {
                  _mapController.setMapStyle(null); // Default light style
                }
              },
              // Enable My Location
              myLocationEnabled: true,
              myLocationButtonEnabled:
                  true, // Enable button to help user center
              // Padding for Visible Region
              padding: EdgeInsets.only(top: topPadding, bottom: bottomPadding),

              markers: markers, // Pass built markers directly
              zoomControlsEnabled: false,
            ),

            // 2. Top Safe Area (Header + Search)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Greeting Header
                        HomeHeader(userName: userName),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Search Bar
                    const SearchBarWithFilters(),
                  ],
                ),
              ),
            ),

            // 3. Draggable Bottom Sheet (Nearby Spaces + Active Card)
            DraggableScrollableSheet(
              initialChildSize: 0.45,
              minChildSize: 0.2, // Collapsed
              maxChildSize: 0.85, // Expanded
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.black : Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDarkMode ? Colors.black54 : Colors.black12,
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: ListView(
                    controller: scrollController,
                    physics:
                        const ClampingScrollPhysics(), // Prevent map interference
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      const SizedBox(height: 12),
                      // Drag Handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Active Booking Card (Conditional)
                      if (userId != null)
                        StreamBuilder<SessionModel?>(
                          stream: _bookingService.getActiveOrUpcomingSession(
                            userId,
                          ),
                          builder: (context, sessionSnapshot) {
                            if (sessionSnapshot.hasError) {
                              debugPrint(
                                "Active Session Stream Error: ${sessionSnapshot.error}",
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: Text(
                                  "Error loading session: ${sessionSnapshot.error}",
                                  style: const TextStyle(color: Colors.red),
                                ),
                              );
                            }
                            if (sessionSnapshot.hasData &&
                                sessionSnapshot.data != null) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: ActiveSessionCard(
                                  session: sessionSnapshot.data!,
                                  onDirectionsTap: () =>
                                      _focusOnSpace(sessionSnapshot.data!),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),

                      // "Nearby Spaces" Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Nearby Spaces",
                            style: TextStyle(
                              color: isDarkMode ? Colors.white : Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              "View all",
                              style: TextStyle(
                                color: isDarkMode
                                    ? const Color(0xFFBCFF00)
                                    : Theme.of(
                                        context,
                                      ).primaryColor, // Primary Color
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Center(child: CircularProgressIndicator()),

                      if (snapshot.hasError)
                        Center(child: Text('Error: ${snapshot.error}')),

                      // Vertical List of Spaces
                      if (snapshot.hasData)
                        ...spaces.map(
                          (space) => SpaceCard(
                            space: space,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      SpaceDetailsScreen(space: space),
                                ),
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 80), // Bottom Safe Area
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
