# LoSpace Admin App Implementation Plan

## Goal Description

Build the LoSpace Admin App in `z:\Prototype\flutter_application_2`.
Theme: Black background, Neon Green (#BCFF00) accents.

## User Review Required

- **Directory**: Confirming usage of `flutter_application_2`.
- **Firebase**: Assuming existing config can be reused/mocked until provided.

## Proposed Changes

### 1. Project Setup

- **Directory**: `z:\Prototype\flutter_application_2`
- **Dependencies**: `firebase_core`, `cloud_firestore`, `firebase_auth`, `provider`, `google_maps_flutter`, `intl`.
- **Theme**: `scaffoldBackgroundColor: Colors.black`, `primaryColor: Color(0xFFBCFF00)`.

### 2. Data Layer

- **Models**:
  - `Space` (from user app)
  - `Booking` (new)
  - `Ticket` (new)
  - `AppUser` (user profile)
- **Repositories**: `SpaceRepository`, `BookingRepository`, `TicketRepository`.

### 3. UI Features

- **Home**: Dashboard with Live toggle and Capacity stats.
- **Bookings**: List view of bookings.
- **Profile**: Space editor (Photos, Features, etc.) + Read-only ratings.
- **Tickets**: Issue tracker with status updates.

### 4. Authentication & Registration (New)

- **AuthRepository**:
  - `verifyPhoneNumber(String phone)`
  - `signInWithCredential(String verificationId, String smsCode)`
- **Screens**:
  - `LoginScreen`: Enter phone number.
  - `RegistrationScreen`: Layout with TextFields and Google Map for location picking.
  - `OtpScreen`: Verification input.
  - `SuccessScreen`: "Thank you for registering..."
- **Data Model**:
  - `Registration`: Store pending owner details in `registrations` collection.
- **Workflow**:
  - Unauthenticated -> Login Screen.
  - "Register Now" -> Registration Screen -> OTP -> Success (Wait for manual approval/contact).
  - Login -> OTP -> Home Screen (if approved owner).

## Verification

- Build and run on Chrome/Emulator.
- Verify Theme.
- Test "Live" toggle persistence.
- Test Form inputs on Profile.
