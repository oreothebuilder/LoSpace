# LoSpace Admin App Development Task List

- [/] **Project Setup**

  - [/] Use existing project `z:\Prototype\flutter_application_2`
  - [/] Clean up and initialize structure
  - [/] Configure Theme (Black & Neon Green #BCFF00)
  - [x] Setup Firebase Dependencies
  - [x] Configure `firebase_options.dart`

- [x] **Data Layer**

  - [x] Port `Space` and `User` models
  - [x] Create `Booking` and `Ticket` models
  - [x] Implement Repositories

- [x] **UI Implementation**

  - [x] **Home Screen** (Global Live/Unlive, Capacity, User List)
  - [x] **Bookings Screen** (List & Details) - Verified Mock Data
  - [x] **Profile Screen** (Edit Space Info, View Ratings) - Verified Mock Data & UI
  - [x] **Tickets Screen** (Issue Management) - Verified Mock Data & UI

- [x] **Integration**

  - [x] Wiring UI to Repositories
  - [/] Verification (Debugging fixed)

- [x] **Authentication & Registration**
  - [x] **Auth Repository**: Phone Auth implementation
  - [x] **Login Screen**: Phone number input
  - [x] **Registration Screen**: Form (Name, Space Name, Capacity, Location Picker)
  - [x] **OTP Screen**: Verify code for Login/Registration
  - [x] **Data Storage**: Save pending registrations to `registrations` collection
  - [x] **Auth Gate**: Redirect to Login or Home based on auth state
  - [x] **Strict Access Control**: Verify logged-in user against `registrations`.
