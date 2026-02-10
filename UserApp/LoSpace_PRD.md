# LoSpace Product Requirements Document (PRD)

**Version:** 1.0  
**Date:** January 8, 2026  
**Platform:** Mobile (Flutter)  
**Backend:** Firebase  
**Target Audience:** Students, professionals, remote workers  

---

## 1. Executive Summary

**LoSpace** is a location-based productivity marketplace that connects users seeking focused work environments with physical spaces (libraries, study pods, cafés, coworking spaces). The platform combines real-time space discovery, time-based booking, session management, and in-session support ticketing to create a seamless work experience.

### 1.1 Product Vision

To become the go-to platform for on-demand, verified productivity spaces, enabling users to find their ideal work environment instantly while helping space owners maximize utilization and provide exceptional service.

### 1.2 Core Value Propositions

**For Users:**
- Instant discovery of nearby verified work spaces
- Real-time availability and booking
- QR-based check-in with session tracking
- Built-in focus tools (timer, app blocker, task list)
- Live support during sessions

**For Space Owners:**
- Digital presence and discoverability
- Automated booking management
- Real-time occupancy tracking
- Direct communication channel with users
- Analytics on space utilization

---

## 2. Product Architecture

### 2.1 Technical Stack

- **Frontend:** Flutter (iOS & Android)
- **Backend:** Firebase
  - Authentication (Firebase Auth)
  - Database (Cloud Firestore)
  - Storage (Firebase Storage)
  - Cloud Functions (Firebase Functions)
  - Push Notifications (FCM)
  - Analytics (Firebase Analytics)
- **Maps:** Google Maps SDK
- **Payments:** (Future integration - Stripe/Razorpay)

### 2.2 System Actors

1. **Users** (Students/Professionals)
2. **Space Owners** (Business operators)
3. **System** (Automated processes)

### 2.3 Application Types

1. **User Mobile App** (Flutter - iOS & Android)
2. **Owner Web Dashboard** (Future - Web-based admin panel)

---

## 3. User Flows & Features

### 3.1 Onboarding & Authentication

#### 3.1.1 User Journey
**Screens:** Onboarding carousel → Sign Up / Sign In

**Onboarding Carousel Features:**
- **Screen 1:** "Find your focus zone" - Showcase soundproof pods
- **Screen 2:** Space variety showcase
- **Screen 3:** Features highlight
- Skip button available
- Progress indicators (dots)

**Authentication Options:**
1. **Email/Password Sign Up**
   - Full Name (required)
   - Email Address (required, validated)
   - Age (required, integer)
   - Password (required, min 8 chars, strength indicator)
   - Re-enter Password (must match)
   - Terms acceptance checkbox
   
2. **Social Sign-In**
   - Continue with Google (OAuth)
   - Continue with Apple (OAuth, iOS)

3. **Sign In**
   - Username or Email
   - Password
   - Show/hide password toggle
   - "Forgot Password?" link
   - "New here? Create an account" link

#### 3.1.2 Firebase Implementation

**Collections:**
```
users/
  {userId}/
    - uid: string
    - fullName: string
    - email: string
    - age: number
    - profilePicture: string (URL)
    - phoneNumber: string (optional)
    - createdAt: timestamp
    - lastLogin: timestamp
    - preferences: map
      - silenceLevel: string
      - priceRange: map {min, max}
      - amenities: array
    - wallet: map
      - balance: number
      - referralCode: string
      - referredBy: string
    - stats: map
      - totalHours: number
      - totalSessions: number
      - favoriteSpaces: array
```

**Auth Flow:**
1. Firebase Auth handles authentication
2. On successful auth, create/update user document
3. Generate unique referral code
4. Set up FCM token for notifications
5. Navigate to Home screen

---

### 3.2 Home Screen (Discovery)

#### 3.2.1 Layout Components

**Top Section:**
- **Greeting:** "Good Morning/Afternoon/Evening, {FirstName} 👋"
- **Tagline:** "Ready to find your focus?"
- **Hamburger Menu** (left)
- **Notification Bell** (top right, with badge count)

**Search & Filter Bar:**
- **Search Input:** "Where do you want to work?"
- **Filter Icon:** Opens advanced filter modal
- Debounced search (300ms delay)
- Location autocomplete

**Quick Filter Chips:**
- 🔇 Silence (toggle)
- ☕ Café (toggle)
- 📝 Whiteboard (toggle)
- Custom filters from preferences

**Map View:**
- Interactive Google Maps
- Space markers with pricing bubble
- Selected filter highlights on map
- User location indicator
- Map/List toggle button
- Zoom controls

**Current Session Banner** (if active):
- "🔵 CURRENT SESSION"
- Space name: "Focus Pod Alpha"
- Time: "14:00 - 15:00 Today"
- QR scan button (right)
- Tap to open session details

**Nearby Spaces List:**
- Section header: "Nearby Spaces" | "View all" link
- Space cards showing:
  - Image thumbnail (rounded corners)
  - Star rating (e.g., "⭐ 4.9")
  - Space name
  - Location: "0.2 mi • Downtown"
  - Amenities icons: Capacity, WiFi speed, Type
  - Price: "$15/hr" (bold, green)

**Bottom Navigation:**
- 🏠 Home
- 🔍 Find
- 📅 Bookings (highlighted when active)
- 👤 Profile

#### 3.2.2 Firebase Queries

**Real-time Space Listening:**
```
spaces/
  {spaceId}/
    - name: string
    - ownerId: string
    - location: geopoint
    - address: string
    - description: string
    - images: array[strings]
    - rating: number
    - reviewCount: number
    - pricePerHour: number
    - amenities: map
      - wifiSpeed: string ("1Gbps")
      - wifiType: string ("Fiber WiFi")
      - silenceLevel: string ("Silent/Soundproof")
      - capacity: number
      - seating: string ("Herman M. Ergo Chairs")
      - extras: array ["Espresso", "Whiteboard"]
    - availability: map
      - isOpen: boolean
      - spotsAvailable: number
      - totalSpots: number
      - openingTime: string
      - closingTime: string
    - tags: array ["fast_booking", "private", "cafe"]
    - features: array
    - rules: array
    - createdAt: timestamp
    - updatedAt: timestamp
```

**Geolocation Query:**
```dart
// Firebase GeoFlutterFire for radius search
GeoFirePoint center = geo.point(
  latitude: userLat, 
  longitude: userLng
);

Stream<List<DocumentSnapshot>> stream = geo
  .collection(collectionRef: firestore.collection('spaces'))
  .within(
    center: center, 
    radius: 10, // km
    field: 'location'
  );
```

**Filtering Logic:**
- Client-side filtering for immediate response
- Server-side filtering for complex queries
- Composite indexes for multi-field filtering

---

### 3.3 Space Profile Screen

#### 3.3.1 Screen Components

**Header:**
- Full-width hero image (carousel if multiple)
- Back button (top left)
- Share button (top right)
- Image indicator dots

**Title Section:**
- Star rating badge: "⭐ 4.8 (128 reviews)"
- Space name: "Neon Nexus Pods"
- Location pin + address: "Downtown District • 0.5 miles away"

**Feature Badges:**
- ⚡ Fast Booking
- 🪑 5 spots left
- 🔒 Private

**Description:**
- Full text description
- Expandable "Read more" if long

**Facilities Grid:**
- Card-style facility indicators:
  - WiFi icon | "1Gbps" | "Fiber WiFi"
  - Coffee icon | "Espresso" | "Unlimited"
  - Soundproof icon | "Silent" | "Soundproof"
  - Chair icon | "Herman M." | "Ergo Chairs"

**Pricing Section:**
- "TOTAL PRICE"
- Large "$15 /hr" display
- "Reserve Slot →" button (full-width, lime green)

**Mini Map:**
- Static map preview with pin
- Full address below
- Tap to open in Maps app

**Ratings Breakdown:**
- Section header: "Ratings" | "See all" link
- Bar charts for:
  - Noise Level: 5.0
  - WiFi Speed: 4.9
  - Comfort: 4.5

**Reviews Section:**
- User avatar
- Name: "Alex Chen"
- Star rating: ⭐⭐⭐⭐⭐
- Time: "2d ago"
- Review text
- "Load more reviews" button

#### 3.3.2 Booking Flow

**Reserve Slot Button Click:**
1. Open time picker modal
2. Show available time slots
3. Select start time and duration
4. Calculate total price
5. Show booking confirmation screen
6. Process payment (if applicable)
7. Create booking document
8. Show booking confirmation
9. Send notification to owner
10. Navigate to Bookings screen

**Firebase Booking Creation:**
```
bookings/
  {bookingId}/
    - userId: string
    - spaceId: string
    - spaceName: string
    - spaceImage: string
    - status: string ("pending", "confirmed", "active", "completed", "cancelled")
    - startTime: timestamp
    - endTime: timestamp
    - duration: number (hours)
    - pricePerHour: number
    - totalPrice: number
    - checkInTime: timestamp (nullable)
    - checkOutTime: timestamp (nullable)
    - qrCode: string (generated)
    - sessionData: map (if active)
    - createdAt: timestamp
    - updatedAt: timestamp
```

---

### 3.4 Bookings Screen

#### 3.4.1 Layout

**Header:**
- "Bookings" title
- Search icon (top right)
- Notification bell (top right)

**Tab Switcher:**
- "Upcoming" (default)
- "History"

**Filter Chips (Below tabs):**
- ✅ All (default, lime green)
- 📚 Pods (dark)
- ☕ Cafés (dark)
- 📚 Libraries (dark)

**Booking Cards:**

**Active Booking:**
- Green status indicator dot
- Space image thumbnail (rounded)
- "Downtown Pod" | "Active" badge (lime green)
- Location: "📍 WeWork, 3rd Floor"
- Time: "🕐 2:00 PM - 4:00 PM"
- Two buttons:
  - "🔓 Unlock" (dark, half-width)
  - "🧭 Directions" (lime, half-width)

**Upcoming Booking:**
- Space image
- "Central Library..." | "Upcoming" badge
- Location: "📍 Main Branch, Quiet Zone"
- Time: "📅 Tomorrow • 10:00 AM"
- "View Ticket →" button (lime, full-width)

**Pending Booking:**
- Space image
- "Study Room A" | "Pending" badge (yellow)
- Location: "📍 University Center"
- Time: "📅 Oct 24 • 1:30 PM"

**Completed Booking:**
- Grayed out appearance
- "The Coffee Lab" | "COMPLETED" badge
- Date: "Oct 12 - 2 Hours"
- "Rebook" button (outline style)

#### 3.4.2 Booking States

**State Transitions:**
```
pending → confirmed (owner accepts) → active (user checks in) → completed (user checks out)
                    ↓
                cancelled (by user or owner)
```

**Actions by State:**
- **Pending:** Cancel booking, View details
- **Confirmed:** View ticket, Get directions, Check in, Cancel (with penalty)
- **Active:** Unlock/Check-in, End session, Get directions, Raise ticket
- **Completed:** Rebook, Leave review, View receipt
- **Cancelled:** View reason, Rebook

---

### 3.5 Grind Page (Active Session)

#### 3.5.1 Session Screen Layout

**Header:**
- Back button
- "LoSpace" logo (lime green)
- Space name: "Downtown Library - Pod 4"
- Location: "📍 AUSTIN, TX"
- Menu (⋮) button

**End Session Card:**
- QR code icon
- "End Session"
- "Scan exit code"
- "EXIT ↗" button (right aligned)

**Timer Alert:**
- "🕐 Closes in 2h 15m (22:00)"
- Yellow/warning color if < 30 min

**Focus Mode Timer:**
- Large circular progress indicator
- "FOCUS MODE" label
- "25:00" countdown (large)
- "Until break" subtitle
- Glowing green effect around circle

**Control Buttons:**
- 🔄 Reset (left circular button)
- ▶️ START (center, large, lime green pill)
- ⚙️ Settings (right circular button)

**Session Tools Section:**
- "Session Tools" header (lime accent)

**Tasks Card:**
- ✅ Tasks icon
- "Finish Chapter 4 notes" (unchecked)
- "Review flashcards" (checked, strikethrough)
- "+ ADD NEW" button (lime)

**Feature Cards Grid (2 columns):**

1. **App Block Card:**
   - 🚫 Icon
   - "App Block"
   - "Notifications muted"
   - Toggle indicator (off)

2. **Order Card:**
   - ☕ Icon
   - "Order"
   - "Snacks & Drinks"
   - Arrow indicator (→)

**Spotify Integration Card:**
- "🟢 NOW PLAYING"
- Album art thumbnail
- "Lo-Fi Beats to Study To"
- "Spotify • Chill Cow"
- Previous | Pause/Play | Next buttons

#### 3.5.2 Session Management

**Session Start (Check-In):**
1. User scans QR code at space
2. Validate booking ID and time
3. Create active session document
4. Update booking status to "active"
5. Start session timer
6. Initialize session tools
7. Send notification to owner

**Session Document:**
```
sessions/
  {sessionId}/
    - bookingId: string
    - userId: string
    - spaceId: string
    - checkInTime: timestamp
    - scheduledEndTime: timestamp
    - actualEndTime: timestamp (nullable)
    - focusTimer: map
      - mode: string ("pomodoro", "custom")
      - duration: number (minutes)
      - breaks: array
      - totalFocusTime: number
    - tasks: array[
        {
          id: string,
          text: string,
          completed: boolean,
          createdAt: timestamp
        }
      ]
    - appBlock: map
      - enabled: boolean
      - blockedApps: array
    - musicIntegration: map
      - service: string ("spotify")
      - currentTrack: string
      - playlistId: string
    - tickets: array (references to ticket IDs)
    - status: string ("active", "paused", "completed")
```

**Focus Timer Logic:**
- Pomodoro default: 25 min work, 5 min break
- Custom timer option (5-90 minutes)
- Background timer using Flutter WorkManager
- Local notifications for breaks
- Pause/resume functionality
- Reset option

**Task Management:**
- Add new task (text input)
- Toggle completion (checkbox)
- Delete task (swipe to delete)
- Persist to Firebase in real-time
- Local storage backup

**App Block Feature:**
- Toggle on/off
- Integrates with Digital Wellbeing (Android)
- Screen Time API (iOS)
- Mute notifications during session
- Whitelist essential apps

**Order Feature:**
- View space menu (if available)
- Place order through owner
- Creates support ticket internally
- Track order status

**Music Integration:**
- Spotify SDK integration
- Show currently playing track
- Basic controls (play/pause/skip)
- Pre-curated focus playlists
- Volume control

**Session Extension:**
- Show alert 15 minutes before end
- "Extend Session" button
- Check space availability
- Calculate additional cost
- Update booking end time

**Session Checkout:**
1. User scans exit QR code OR manually checks out
2. Stop all timers
3. Update session end time
4. Calculate total session duration
5. Update booking status to "completed"
6. Trigger payment processing
7. Generate session summary
8. Send receipt
9. Prompt for space review
10. Navigate to session summary screen

---

### 3.6 Support Tickets (In-Session)

#### 3.6.1 Ticket Creation Flow

**Access Point:**
- "Raise Ticket" button in session menu (⋮)
- Quick issue buttons in session tools

**Ticket Modal:**
- Issue category selection:
  - 🌐 WiFi Issue
  - ⚡ Power/Charging Issue
  - 📢 Disturbance/Noise
  - 🌡️ Temperature/AC
  - 🧹 Cleanliness
  - 🔧 Equipment/Furniture
  - ☕ Amenity Request
  - 🆘 Emergency
  - Other

**Issue Details:**
- Text area for description
- Photo attachment (optional)
- Urgency selector (Low, Medium, High)
- Submit button

**Ticket Submission:**
1. Validate required fields
2. Upload photos to Firebase Storage
3. Create ticket document
4. Send real-time notification to owner
5. Show confirmation to user
6. Add ticket to session

#### 3.6.2 Ticket Data Model

```
tickets/
  {ticketId}/
    - sessionId: string
    - bookingId: string
    - userId: string
    - userName: string
    - spaceId: string
    - spaceName: string
    - category: string
    - description: string
    - photos: array[strings] (URLs)
    - urgency: string ("low", "medium", "high")
    - status: string ("open", "in_progress", "resolved", "closed")
    - createdAt: timestamp
    - updatedAt: timestamp
    - assignedTo: string (owner ID)
    - ownerResponse: string (nullable)
    - resolutionTime: timestamp (nullable)
    - userRating: number (nullable, 1-5)
```

#### 3.6.3 Ticket Lifecycle

**States:**
1. **Open:** Just created, awaiting owner response
2. **In Progress:** Owner is working on it
3. **Resolved:** Owner marked as fixed
4. **Closed:** User confirmed resolution

**User View:**
- Ticket list in profile → "Past Sessions"
- In-app notification on status change
- Push notification for updates
- Filter by status

**Owner Dashboard View:**
- Real-time ticket feed
- Grouped by urgency
- Quick action buttons
- Response templates

**Notifications:**
- User → Owner: New ticket, urgent escalation
- Owner → User: Status update, resolution
- Automated: Response time warnings

---

### 3.7 Past Sessions & History

**Access:** Profile → Past Sessions OR Bookings → History tab

**Past Sessions View:**
- "Past Sessions" header
- Session cards showing:
  - Space name and image
  - Date and duration
  - Total focus time
  - Tasks completed count
  - "View Details" button

**Session Detail View:**
- Full session metrics
- Focus time breakdown (charts)
- Task completion list
- Tickets raised (with status badges)
- Review prompt if not left

**Tickets Section (in Profile):**
- "Raised Tickets" (top right corner indicator)
- Badge count: "3" (number of open tickets)
- Ticket list grouped by status:
  - 🔴 Open
  - 🟡 In Progress  
  - 🟢 Resolved
  - ⚫ Closed
- Each ticket shows:
  - Category icon
  - Issue title
  - Space name
  - Status badge
  - Time stamp
  - "View Details" action

---

### 3.8 Settings Screen

**Access:** Sidebar → Settings

**Settings Options:**

**Appearance:**
- 🌓 Dark/Light Mode toggle
- System default option

**Notifications:**
- Push notifications toggle
- Booking reminders
- Session alerts
- Ticket updates
- Promotional messages

**Language:**
- Language selector (dropdown)
- Supported languages list

**Location:**
- Default search location
- Location permission status
- Manual location entry

**Contact:**
- Contact us (email, phone, chat)
- Support ticket system
- FAQ link

**Legal:**
- Terms of Service
- Privacy Policy
- Licenses

**Account:**
- Delete account option
- Data export
- Logout

---

### 3.9 Profile Screen

**Profile Header:**
- Profile picture (circular, with upload option)
- Name
- Email
- Edit profile button

**Stats Cards:**
- Total hours studied
- Sessions completed
- Favorite spaces
- Points/rewards (future)

**Wallet Section:**
- Balance display
- Add funds button
- Transaction history
- Referral code

**Referral Program:**
- "Refer & Earn" section
- Referral code with copy button
- Share link button
- Earnings from referrals

**Quick Actions:**
- Favorite spaces
- Payment methods
- Booking preferences
- Help center

---

## 4. Space Owner Dashboard (Web - Future Phase)

### 4.1 Owner Onboarding

**Registration Flow:**
1. Business information (name, type, tax ID)
2. Space details (name, address, capacity)
3. Amenities and features
4. Pricing setup
5. Upload photos
6. Operating hours
7. Bank account details
8. Verification documents
9. Review and submit

**Approval Process:**
- LoSpace admin reviews
- Verification call scheduled
- Physical inspection (if needed)
- QR codes generated
- Dashboard access granted

### 4.2 Dashboard Modules

**Overview:**
- Today's bookings count
- Active sessions count
- Revenue today/week/month
- Occupancy rate
- Quick stats

**Bookings Management:**
- Upcoming bookings list
- Accept/reject pending bookings
- View booking details
- Manual booking creation
- Cancellation management

**Live Occupancy:**
- Real-time seat map
- Available vs occupied
- Current users list
- Session durations
- Check-in alerts

**Tickets Dashboard:**
- Active tickets feed (real-time)
- Grouped by urgency
- Quick response actions
- Status update buttons
- Ticket history
- Resolution time analytics

**Space Management:**
- Edit space information
- Update photos
- Modify amenities
- Price adjustments
- Availability calendar
- Open/close space toggle

**Analytics:**
- Booking trends (charts)
- Revenue reports
- Peak hours analysis
- User demographics
- Average session duration
- Seat utilization rate
- Review ratings trends

**QR Code Management:**
- Download QR codes (check-in and exit)
- Regenerate codes
- Multiple entry points
- Print-ready formats

---

## 5. Technical Implementation Details

### 5.1 Firebase Architecture

**Authentication:**
- Email/password authentication
- Google OAuth
- Apple Sign-In
- Phone number verification (optional)
- Password reset flow
- Email verification

**Firestore Database Structure:**

```
/users/{userId}
/spaces/{spaceId}
/bookings/{bookingId}
/sessions/{sessionId}
/tickets/{ticketId}
/reviews/{reviewId}
/transactions/{transactionId}
/notifications/{notificationId}
/analytics/{analyticsId}
/owner_profiles/{ownerId}
```

**Security Rules:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Anyone can read space information
    match /spaces/{spaceId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                      get(/databases/$(database)/documents/owner_profiles/$(request.auth.uid)).data.verified == true;
    }
    
    // Users can read their own bookings
    match /bookings/{bookingId} {
      allow read: if request.auth != null && 
                     (resource.data.userId == request.auth.uid || 
                      resource.data.ownerId == request.auth.uid);
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
      allow update: if request.auth != null && 
                       (resource.data.userId == request.auth.uid || 
                        resource.data.ownerId == request.auth.uid);
    }
    
    // Similar rules for sessions, tickets, etc.
  }
}
```

**Cloud Functions:**

1. **onBookingCreated:**
   - Send notification to owner
   - Generate QR codes
   - Update space availability
   - Create calendar event

2. **onSessionStart:**
   - Update booking status
   - Decrement available spots
   - Send check-in notification
   - Start session tracking

3. **onSessionEnd:**
   - Calculate duration and cost
   - Process payment
   - Increment available spots
   - Send receipt
   - Update user stats

4. **onTicketCreated:**
   - Send urgent notification to owner
   - Create support channel
   - Log to analytics

5. **scheduledBookingReminders:**
   - Run every 15 minutes
   - Check upcoming bookings
   - Send reminder notifications

6. **dailyAnalyticsAggregation:**
   - Run at midnight
   - Aggregate daily stats
   - Update owner dashboards

### 5.2 Flutter App Architecture

**State Management:** Provider / Riverpod / Bloc (recommended)

**Project Structure:**
```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── services/
│       ├── auth_service.dart
│       ├── firestore_service.dart
│       ├── storage_service.dart
│       ├── notification_service.dart
│       └── location_service.dart
├── models/
│   ├── user.dart
│   ├── space.dart
│   ├── booking.dart
│   ├── session.dart
│   └── ticket.dart
├── providers/
│   ├── auth_provider.dart
│   ├── spaces_provider.dart
│   ├── bookings_provider.dart
│   └── session_provider.dart
├── screens/
│   ├── onboarding/
│   ├── auth/
│   ├── home/
│   ├── space/
│   ├── booking/
│   ├── session/
│   ├── profile/
│   └── settings/
├── widgets/
│   ├── common/
│   ├── space_card.dart
│   ├── booking_card.dart
│   └── custom_timer.dart
└── navigation/
    └── app_router.dart
```

**Key Packages:**
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Firebase
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
  cloud_firestore: ^4.13.0
  firebase_storage: ^11.5.0
  firebase_messaging: ^14.7.0
  firebase_analytics: ^10.7.0
  
  # State Management
  provider: ^6.1.0
  
  # Maps & Location
  google_maps_flutter: ^2.5.0
  geolocator: ^10.1.0
  geocoding: ^2.1.1
  
  # QR Code
  qr_flutter: ^4.1.0
  mobile_scanner: ^3.5.0
  
  # UI/UX
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  flutter_svg: ^2.0.9
  
  # Utilities
  intl: ^0.18.1
  url_launcher: ^6.2.1
  share_plus: ^7.2.1
  image_picker: ^1.0.4
  
  # Notifications
  flutter_local_notifications: ^16.2.0
  
  # Timer
  circular_countdown_timer: ^0.2.3
```

### 5.3 Real-Time Features Implementation

**Space Availability Updates:**
```dart
// Listen to space availability changes
StreamBuilder<DocumentSnapshot>(
  stream: FirebaseFirestore.instance
    .collection('spaces')
    .doc(spaceId)
    .snapshots(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final space = snapshot.data!;
      final spotsLeft = space['availability']['spotsAvailable'];
      return Text('$spotsLeft spots left');
    }
    return CircularProgressIndicator();
  },
);
```

**Active Session Sync:**
```dart
// Real-time session updates
StreamBuilder<DocumentSnapshot>(
  stream: FirebaseFirestore.instance
    .collection('sessions')
    .doc(sessionId)
    .snapshots(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final session = Session.fromFirestore(snapshot.data!);
      return SessionWidget(session: session);
    }
    return LoadingWidget();
  },
);
```

**Ticket Status Updates:**
```dart
// Listen to ticket updates
FirebaseFirestore.instance
  .collection('tickets')
  .where('userId', isEqualTo: currentUserId)
  .where('status', whereIn: ['open', 'in_progress'])
  .snapshots()
  .listen((snapshot) {
    // Update UI with new ticket status
    final tickets = snapshot.docs.map((doc) => 
      Ticket.fromFirestore(doc)
    ).toList();
    notifyListeners();
  });
```

### 5.4 Offline Support

**Firestore Persistence:**
```dart
// Enable offline persistence
FirebaseFirestore.instance.settings = Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

**Offline Handling Strategy:**
1. Cache user bookings locally
2. Queue write operations when offline
3. Show offline indicator
4. Sync when connection restored
5. Handle conflicts gracefully

### 5.5 Push Notifications

**FCM Integration:**

**Notification Types:**
1. Booking confirmation
2. Check-in reminder (30 min before)
3. Session ending soon (15 min before)
4. Ticket status update
5. Payment receipt
6. Promotional messages
7. Owner responses

**Notification Handling:**
```dart
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  // Handle foreground notification
  showLocalNotification(message);
});

FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  // Handle notification tap
  navigateToScreen(message.data);
});
```

**Local Notifications:**
- Session timers
- Break reminders
- Task deadlines
- Offline mode alerts

---

## 6. QR Code System

### 6.1 QR Code Generation

**Check-In QR Code:**
- Format: `lospace://checkin/{spaceId}/{bookingId}`
- Generated on booking confirmation
- Stored in booking document
- Displayed in booking ticket

**Check-Out QR Code:**
- Format: `lospace://checkout/{spaceId}/{sessionId}`
- Generated on check-in
- Physically placed at space exit
- Universal for each space

### 6.2 QR Scanning Flow

**Check-In Process:**
1. User taps "Unlock" on booking
2. Camera opens with QR scanner
3. Scan check-in QR code at entrance
4. Validate booking ID and time
5. Check if within valid time window (±15 min)
6. Create session document
7. Update booking status
8. Show success animation
9. Navigate to Grind Page

**Check-Out Process:**
1. User taps "End Session" on Grind Page
2. Camera opens with QR scanner
3. Scan exit QR code
4. Validate session ID
5. Stop timers
6. Calculate duration
7. Update session end time
8. Show session summary
9. Prompt for review

**Manual Override:**
- "Can't scan? Enter code manually"
- Owner verification code
- Admin override capability
- Geofence verification as backup

### 6.3 Security Measures

- Time-bound validity
- One-time use for check-in codes
- Encrypted QR data
- Server-side validation
- Location verification (optional)
- Anti-fraud detection

---

## 7. Payment Integration (Future Phase)

### 7.1 Payment Flow

**Booking Payment:**
1. User selects time slot
2. Calculate total (price × duration)
3. Show payment breakdown
4. Select payment method
5. Process payment
6. Generate receipt
7. Confirm booking

**Wallet System:**
- Add money to wallet
- Auto-debit for bookings
- Refund to wallet
- Transaction history
- Referral credits

**Payment Methods:**
- Credit/Debit cards
- UPI (India)
- Digital wallets
- Net banking
- Pay at venue (limited)

### 7.2 Pricing Models

**Hourly Rates:**
- Base price per hour
- Peak hour surcharge
- Off-peak discounts
- Bulk hour packages

**Subscription Plans:**
- Monthly unlimited
- Weekly passes
- Student discounts
- Corporate packages

**Dynamic Pricing:**
- Demand-based pricing
- Last-minute deals
- Early bird discounts
- Loyalty rewards

---

## 8. Analytics & Tracking

### 8.1 User Analytics

**Events to Track:**
- App opens
- Screen views
- Search queries
- Filter usage
- Space views
- Booking attempts
- Booking completions
- Session duration
- Feature usage (timer, tasks, app block)
- Ticket creation
- Review submissions

**User Metrics:**
- DAU/MAU
- Session length
- Retention rate
- Churn rate
- Conversion rate
- Average booking value
- Feature adoption rate

### 8.2 Space Analytics

**Performance Metrics:**
- Occupancy rate
- Average session duration
- Revenue per space
- Peak hours
- No-show rate
- Review ratings
- Ticket frequency
- Response time

### 8.3 Firebase Analytics Implementation

```dart
// Log custom events
FirebaseAnalytics.instance.logEvent(
  name: 'space_viewed',
  parameters: {
    'space_id': spaceId,
    'space_name': spaceName,
    'price': price,
    'category': category,
  },
);

// Track screen views
FirebaseAnalytics.instance.setCurrentScreen(
  screenName: 'home_screen',
);

// User properties
FirebaseAnalytics.instance.setUserProperty(
  name: 'user_type',
  value: 'student',
);
```

---

## 9. Error Handling & Edge Cases

### 9.1 Booking Conflicts

**Double Booking Prevention:**
- Optimistic locking on seat availability
- Real-time availability checks
- Transaction-based booking creation
- Retry logic with exponential backoff

**Overbooking Scenario:**
- Immediate notification to user
- Automatic refund
- Alternative space suggestions
- Compensation credits

### 9.2 Session Issues

**Early Checkout:**
- Refund unused time (prorated)
- Update availability immediately
- Prompt reason (optional)

**Late Checkout:**
- Grace period (5 minutes)
- Overage charges
- Automatic checkout after grace period
- Penalty for repeated offenses

**No-Show:**
- Mark booking as no-show after 15 min
- Release seat availability
- Partial refund (minus fee)
- Impact on user reliability score

### 9.3 Network Issues

**Offline During Session:**
- Session continues locally
- Timer runs offline
- Tasks saved locally
- Sync on reconnection

**Failed Check-In:**
- Retry mechanism
- Manual verification option
- Owner assistance
- Fallback to booking ID

**Failed Payment:**
- Payment retry flow
- Alternative payment methods
- Hold booking for 15 minutes
- Clear error messages

### 9.4 QR Code Issues

**QR Not Scanning:**
- Manual code entry
- Owner verification code
- Geofence backup
- Support call option

**Invalid QR Code:**
- Error message
- Correct code display
- Report issue option

---

## 10. Security & Privacy

### 10.1 Data Protection

**User Data:**
- Encryption at rest and in transit
- GDPR compliance
- Data minimization
- Right to erasure
- Data export capability

**Payment Data:**
- PCI DSS compliance
- Tokenization
- No card data storage
- Secure payment gateway

**Location Data:**
- Purpose limitation
- User consent
- Anonymous aggregation
- Clear privacy policy

### 10.2 Authentication Security

**Password Requirements:**
- Minimum 8 characters
- Mix of characters required
- Strength indicator
- Breach detection

**Session Management:**
- Token-based auth
- Automatic timeout (30 days)
- Device tracking
- Logout from all devices

**Two-Factor Authentication (Future):**
- SMS OTP
- Email verification
- Authenticator app
- Biometric authentication

### 10.3 Anti-Fraud Measures

**User Verification:**
- Email verification required
- Phone number verification (optional)
- Profile completeness score
- Social login validation

**Booking Fraud Prevention:**
- Rate limiting on bookings
- Payment verification
- Unusual pattern detection
- User reliability score

**Space Verification:**
- Owner identity verification
- Business license check
- Physical inspection
- Review moderation

---

## 11. Performance Optimization

### 11.1 App Performance

**Image Optimization:**
- Lazy loading
- Progressive loading
- Cached network images
- Thumbnail generation
- WebP format

**Database Queries:**
- Indexed fields
- Pagination (25 items per page)
- Query caching
- Denormalized data where needed

**App Size:**
- Code splitting
- Dynamic feature modules
- Asset optimization
- Unused code elimination

### 11.2 Backend Performance

**Firebase Optimization:**
- Composite indexes
- Query cursor pagination
- Background processing via Cloud Functions
- CDN for static assets
- Connection pooling

**Caching Strategy:**
- Space data (1 hour)
- User profile (session)
- Images (7 days)
- Search results (5 minutes)

---

## 12. Testing Strategy

### 12.1 Unit Testing

**Components to Test:**
- Models (data validation)
- Services (API calls)
- Utilities (helper functions)
- State management (provider logic)

**Target Coverage:** 70%+

### 12.2 Integration Testing

**Flows to Test:**
- Complete authentication flow
- Search and filter
- Booking creation
- Session lifecycle
- Payment processing
- Notification delivery

### 12.3 UI Testing

**Widget Testing:**
- Custom widgets
- Screen layouts
- User interactions
- Navigation flows

**Golden Testing:**
- Visual regression testing
- Cross-device rendering
- Theme consistency

### 12.4 User Acceptance Testing

**Beta Testing:**
- Closed beta (50 users)
- Open beta (500 users)
- Feedback collection
- Bug tracking
- Iterative improvements

---

## 13. Launch Strategy

### 13.1 MVP Features (Phase 1)

**Must-Have Features:**
✅ User authentication
✅ Space discovery (map + list)
✅ Basic filters (silence, café, price)
✅ Space profile viewing
✅ Time-based booking
✅ QR check-in/check-out
✅ Active session with timer
✅ Basic task list
✅ Booking management
✅ Support tickets
✅ Push notifications

**Excluded from MVP:**
- Payment integration (manual initially)
- App blocker
- Music integration
- Advanced analytics
- Subscription plans
- Referral program
- Owner dashboard (basic manual ops)

### 13.2 Rollout Plan

**Phase 0: Internal Testing (Week 1-2)**
- Team testing
- Fix critical bugs
- Performance optimization

**Phase 1: Closed Beta (Week 3-4)**
- 5 partner spaces
- 50 beta users
- Daily feedback loops
- Feature refinement

**Phase 2: Limited Launch (Week 5-8)**
- 20 spaces in one city
- 500 users
- Marketing campaign start
- Owner onboarding process

**Phase 3: Public Launch (Week 9+)**
- Scale to 100+ spaces
- Multiple cities
- Full marketing push
- Press coverage

### 13.3 Success Metrics

**Week 1-4:**
- 500 app downloads
- 100 active users
- 50 bookings completed
- 4.0+ app rating

**Month 2-3:**
- 2,000 app downloads
- 500 MAU
- 300 bookings/month
- 50 partner spaces

**Month 4-6:**
- 10,000 app downloads
- 3,000 MAU
- 1,500 bookings/month
- 200 partner spaces
- Revenue positive

---

## 14. Future Enhancements

### 14.1 Phase 2 Features

**Advanced User Features:**
- Social study rooms (shared sessions)
- Group bookings
- Study streak tracking
- Gamification (badges, leaderboards)
- Study partner matching
- Virtual study rooms (optional online mode)

**Owner Features:**
- Full web dashboard
- Advanced analytics
- Dynamic pricing automation
- Membership management
- Staff accounts
- Multi-location support

**Platform Features:**
- In-app payments
- Wallet & refunds
- Subscription plans
- Loyalty program
- Corporate accounts

### 14.2 Phase 3 Features

**AI & Automation:**
- Smart space recommendations
- Predictive availability
- Automated pricing
- Chatbot support
- Noise level monitoring (IoT)

**Social Features:**
- Follow friends
- Share study plans
- Study groups
- Public/private profiles
- Activity feed

**Integrations:**
- Calendar sync (Google, Outlook)
- Productivity apps (Notion, Todoist)
- Music streaming (full featured)
- Learning platforms
- Coworking space APIs

### 14.3 Advanced Analytics

**User Insights:**
- Productivity patterns
- Preferred space types
- Time of day preferences
- Study habits analysis
- Personalized recommendations

**Owner Intelligence:**
- Demand forecasting
- Revenue optimization
- Customer segmentation
- Competitive analysis
- Churn prediction

---

## 15. Design System & Brand Guidelines

### 15.1 Color Palette

**Primary Colors:**
- **Lime Green:** #C8FF00 (CTA, highlights, active states)
- **Dark Background:** #0A0A0A (main background)
- **Card Background:** #1A1A1A (elevated surfaces)

**Secondary Colors:**
- **Light Gray:** #B0B0B0 (secondary text)
- **Medium Gray:** #505050 (borders, dividers)
- **White:** #FFFFFF (primary text)

**Status Colors:**
- **Success:** #00D66B (confirmed, completed)
- **Warning:** #FFC107 (pending, alerts)
- **Error:** #FF3B30 (cancelled, errors)
- **Info:** #007AFF (information)

**Semantic Colors:**
- Active session: Lime green glow
- Upcoming booking: Neutral
- Completed: Grayed out with 40% opacity

### 15.2 Typography

**Font Family:** SF Pro Display (iOS) / Roboto (Android) / Inter (web)

**Text Styles:**
- **H1 (Large Title):** 34px, Bold (Page titles)
- **H2 (Title):** 28px, Semibold (Section headers)
- **H3 (Headline):** 22px, Semibold (Card titles)
- **Body:** 17px, Regular (Main content)
- **Caption:** 13px, Regular (Metadata, timestamps)
- **Button:** 17px, Semibold (CTA text)

### 15.3 Component Library

**Buttons:**
- Primary: Lime green, rounded pill (48px height)
- Secondary: Dark with border, rounded
- Ghost: Text only, lime green
- Icon buttons: 44×44px circular

**Cards:**
- Rounded corners: 16px
- Background: #1A1A1A
- Shadow: subtle elevation
- Padding: 16px

**Input Fields:**
- Height: 56px
- Border radius: 12px
- Background: #1A1A1A
- Focus: Lime green border

**Chips:**
- Pill shaped (infinite border radius)
- Selected: Lime green background
- Unselected: Dark background

**Bottom Navigation:**
- Height: 60px
- Icons: 24×24px
- Selected: Lime green
- Unselected: Gray

---

## 16. Accessibility

### 16.1 WCAG Compliance

**Color Contrast:**
- Minimum 4.5:1 for normal text
- Minimum 3:1 for large text
- High contrast mode support

**Screen Reader Support:**
- Semantic labels on all interactive elements
- Descriptive alt text for images
- Announcement of state changes

**Keyboard Navigation:**
- Tab order logical
- Focus indicators visible
- Keyboard shortcuts

### 16.2 Inclusive Design

**Font Scaling:**
- Support system font size settings
- Test at 200% scale
- Avoid text overflow

**Color Blindness:**
- Don't rely solely on color
- Use icons + text
- Test with color blind simulators

**Motor Impairments:**
- Touch targets min 44×44px
- Adequate spacing between elements
- No precision-required gestures

---

## 17. Localization (Future)

### 17.1 Language Support

**Phase 1:**
- English (US)

**Phase 2:**
- Spanish
- French
- German

**Phase 3:**
- Hindi
- Mandarin
- Arabic
- More languages based on demand

### 17.2 Regional Adaptations

**Date/Time Formats:**
- Locale-based formatting
- 12/24 hour support
- Time zone handling

**Currency:**
- Multi-currency support
- Exchange rate updates
- Local payment methods

**Cultural Considerations:**
- Local amenity preferences
- Regional space types
- Cultural norms in reviews

---

## 18. Support & Documentation

### 18.1 User Support

**In-App Help:**
- FAQ section
- Tutorial videos
- Tooltips for features
- Contextual help

**Support Channels:**
- Email: support@lospace.com
- In-app chat (future)
- Phone support (priority users)
- Social media

**Issue Resolution:**
- Ticket system
- Average response time: 2 hours
- Resolution SLA: 24 hours

### 18.2 Owner Support

**Onboarding:**
- Setup wizard
- Video tutorials
- Personal onboarding call
- Documentation portal

**Ongoing Support:**
- Dedicated account manager (high-volume owners)
- Email support
- Monthly check-ins
- Best practices guide

---

## 19. Legal & Compliance

### 19.1 Terms of Service

**User Agreement:**
- Account responsibilities
- Booking policies
- Cancellation terms
- Acceptable use
- Limitation of liability

**Owner Agreement:**
- Service terms
- Commission structure
- Quality standards
- Liability coverage
- Termination clauses

### 19.2 Privacy Policy

**Data Collection:**
- Personal information
- Location data
- Usage analytics
- Cookie policy

**Data Usage:**
- Service improvement
- Personalization
- Marketing (opt-in)
- Third-party sharing (none for PII)

**User Rights:**
- Access personal data
- Rectification
- Deletion
- Data portability
- Opt-out options

### 19.3 Liability & Insurance

**Platform Liability:**
- Intermediary role clarification
- User-owner relationship
- Dispute resolution
- Force majeure

**Insurance Requirements:**
- Owner liability insurance
- Property damage coverage
- User safety measures

---

## 20. Monitoring & Maintenance

### 20.1 Application Monitoring

**Real-Time Monitoring:**
- Firebase Crashlytics
- Performance monitoring
- Network requests
- Error tracking
- Custom metrics

**Alerts:**
- Crash rate spikes
- API failures
- Payment failures
- Unusual user behavior

### 20.2 Maintenance Schedule

**Regular Updates:**
- Bug fixes: Bi-weekly
- Feature releases: Monthly
- Security patches: As needed
- OS compatibility: With OS releases

**Database Maintenance:**
- Index optimization: Monthly
- Data archival: Quarterly
- Backup verification: Weekly

### 20.3 Incident Response

**Severity Levels:**
- **Critical:** App down, data breach (< 1 hour response)
- **High:** Major feature broken (< 4 hours)
- **Medium:** Minor issue (< 24 hours)
- **Low:** Enhancement request (backlog)

**Response Process:**
1. Detection & alerting
2. Assessment & triage
3. Mitigation & fix
4. Deployment
5. Verification
6. Post-mortem

---

## 21. Appendix

### 21.1 Glossary

- **LoSpace:** A physical space available for booking
- **Session:** Active check-in period at a space
- **Grind Mode:** Focus timer feature during session
- **Spot:** Individual seat or workspace
- **Owner:** Business operator of a LoSpace
- **Ticket:** Support request during active session

### 21.2 API Endpoints (Firebase Functions)

```
POST /api/v1/bookings/create
POST /api/v1/bookings/{id}/cancel
POST /api/v1/sessions/checkin
POST /api/v1/sessions/checkout
POST /api/v1/tickets/create
PATCH /api/v1/tickets/{id}/update
GET /api/v1/spaces/nearby
GET /api/v1/spaces/{id}
POST /api/v1/reviews/create
GET /api/v1/user/bookings
```

### 21.3 Database Schema Summary

**Key Collections:**
- users
- spaces
- bookings
- sessions
- tickets
- reviews
- transactions
- notifications

**Key Relationships:**
- User → Bookings (1:N)
- Space → Bookings (1:N)
- Booking → Session (1:1)
- Session → Tickets (1:N)
- User → Reviews (1:N)
- Space → Reviews (1:N)

### 21.4 Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | Jan 8, 2026 | Product Team | Initial PRD creation |

---

## 22. Conclusion

This PRD outlines a comprehensive vision for LoSpace, a location-based productivity platform that bridges the gap between users seeking focused work environments and space owners looking to maximize their space utilization. The document covers all aspects from user authentication to advanced session management, providing a clear roadmap for development.

The phased approach ensures a solid MVP launch while maintaining flexibility for future enhancements. By focusing on core user needs—easy discovery, reliable booking, and productive session tools—LoSpace aims to become the essential companion for anyone seeking the perfect workspace.

**Next Steps:**
1. Technical architecture review
2. Design mockup finalization
3. Development sprint planning
4. Owner partnership outreach
5. Beta testing preparation

---

**Document Owner:** Product Team  
**Last Updated:** January 8, 2026  
**Status:** Draft for Review  
**Classification:** Internal Use Only
