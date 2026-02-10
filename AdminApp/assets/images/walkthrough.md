# LoSpace Admin App Walkthrough

## Overview

I have built the LoSpace Admin App in `z:\Prototype\flutter_application_2`.
The app uses a **Black & Neon Green (#BCFF00)** theme as requested.

## Features Implemented

### 1. Authentication (New)

- **Login**: Phone number + OTP Login.
- **Registration**: New owners can register with details and location to be approved.

### 2. Home Screen

- **Live/Unlive Toggle**: Big button to control the status.
- **Capacity View**: Progress bar showing filled seats vs total capacity.
- **User List**: Shows users currently in the space.

### 2. Bookings Screen

- Lists all bookings for the space.
- Shows user details, time, and status.

### 3. Tickets Screen

- Lists user tickets/issues.
- Allows updating status: "Working on it", "Fixed", "Can't Fix".

### 4. Profile Screen

- View space details (Name, Address, Rating, Image).
- Edit Name and Address.
- Read-only rating view.

## How to Run

1.  **Configure Firebase**:
    - Ensure `firebase_options.dart` is present in `lib/` (copy from your other project if needed).
    - Uncomment `Firebase.initializeApp()` in `lib/main.dart`.
2.  **Run the App**:
    ```bash
    flutter run
    ```

## Verification Steps

- **Toggle Live Status**: Go to Home, click "GO LIVE". Check if the color changes to Green/Red.
- **Update Profile**: Go to Profile, change the name, click Save.
- **Manage Tickets**: Go to Tickets, tap "Working on it" for an issue, verify the status badge updates.
