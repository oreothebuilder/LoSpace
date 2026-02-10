import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/spaces_repository.dart';
import '../../models/space_model.dart';
import '../space/create_space_screen.dart';
import 'login_screen.dart';
import '../home/main_screen.dart';
import 'access_denied_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepo = context.read<AuthRepository>();
    final spacesRepo = context.read<SpacesRepository>();

    return StreamBuilder<User?>(
      stream: authRepo.authStateChanges,
      builder: (context, snapshot) {
        // If we are waiting for auth state, show loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Check if user is logged in
        if (snapshot.hasData) {
          final user = snapshot.data!;
          debugPrint('AuthGate: User logged in: ${user.uid}');

          // Verify Owner Status
          return FutureBuilder<bool>(
            future: authRepo.isRegisteredOwner(user.phoneNumber ?? ''),
            builder: (context, ownerSnapshot) {
              if (ownerSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (ownerSnapshot.hasData && ownerSnapshot.data == true) {
                // Owner Verified. Now check if they have spaces.
                return StreamBuilder<List<Space>>(
                  stream: spacesRepo.getSpacesForOwner(user.uid),
                  builder: (context, spacesSnapshot) {
                    if (spacesSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final spaces = spacesSnapshot.data ?? [];
                    if (spaces.isEmpty) {
                      debugPrint(
                        'AuthGate: Owner has no spaces. Going to CreateSpaceScreen.',
                      );
                      return const CreateSpaceScreen();
                    }

                    debugPrint(
                      'AuthGate: Owner has spaces. Going to MainScreen.',
                    );
                    return MainScreen(spaceId: spaces.first.id);
                  },
                );
              }

              // Not an Owner
              debugPrint('AuthGate: Not an Owner. Access Denied.');
              return const AccessDeniedScreen();
            },
          );
        }

        // If not logged in, show Login Screen
        debugPrint('AuthGate: No user logged in. Showing LoginScreen.');
        return const LoginScreen();
      },
    );
  }
}
