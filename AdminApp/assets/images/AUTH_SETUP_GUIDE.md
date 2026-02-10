# Setting up Phone Authentication for LoSpace Admin App

Since you want to use the **same database** (Firebase Project) but a **different app** (`flutter_application_2`), you need to register this new app in your existing Firebase project.

## Step 1: Register the Admin App in Firebase

1.  Go to the **Firebase Console** (console.firebase.google.com).
2.  Select your project: **`lospace-app`**.
3.  Click the **Gear icon** (Project Settings) -> **General** tab.
4.  Scroll down to "Your apps" and click **Add app** (Android icon).
5.  Enter the Package Name: **`com.example.flutter_application_2`**
    - _Note: This must match the `applicationId` in `android/app/build.gradle.kts`._
6.  (Important) **App Signing Certificate (SHA-1)**:
    - Phone Auth requires this.
    - To get your SHA-1, open your terminal in `z:\Prototype\flutter_application_2` and run:
      ```bash
      cd android
      ./gradlew signingReport
      ```
    - Copy the `SHA1` from the output (look for `Task :app:signingReport` -> `Variant: debug`).
    - Paste it into the Firebase console field.
7.  Click **Register app**.

## Step 2: Update Configuration Files

1.  **Download `google-services.json`**:
    - After registering, download the file.
    - Place it in: `z:\Prototype\flutter_application_2\android\app\google-services.json`.
2.  **Update `firebase_options.dart`**:
    - The easiest way is to run `flutterfire configure` in your terminal.
    - Since `flutterfire` is not currently found in your terminal, you need to install it first:
      ```bash
      npm install -g firebase-tools
      dart pub global activate flutterfire_cli
      ```
    - **Troubleshooting**: It seems your `firebase` and `flutterfire` commands are not in your system PATH.
    - Run this **PowerShell command** to fix it temporarily and run the configuration:
      ```powershell
      $env:PATH += ";Z:\home\bobthebuilder\.npm-global;C:\Users\damnd\AppData\Local\Pub\Cache\bin"
      flutterfire configure --project=lospace-app
      ```
    - Select `android` and `ios` using arrow keys and spacebar.
    - This will automatically register the apps in Firebase, generate the config files, and update `lib/firebase_options.dart`.

## Step 3: Enable Phone Auth (If not already)

1.  In Firebase Console, go to **Build** -> **Authentication** -> **Sign-in method**.
2.  Ensure **Phone** provider is enabled.
3.  Since you already use it for the User App, it should be ready.

## Step 4: Separation of Users

You asked for a "different set of authentication system". In Firebase, all users live in the same "Users" list. To separate Admins from Regular Users:

- **We implemented a Registration Flow**:
  - When an owner registers in the Admin App, their request is saved to a `registrations` collection.
  - **Logic**: The `AuthGate` in the Admin App can be updated to check if the logged-in phone number exists in your list of "Approved Owners".
  - Currently, the app allows any phone number to login (standard Auth), but you can manually restrict this by adding a check in `AuthGate` or `LoginScreen`.

## Summary

You are sharing the **Database** and **Auth Users list**, but effectively separating them by having two different Apps (packages) that act as different "doors" to the same house.
