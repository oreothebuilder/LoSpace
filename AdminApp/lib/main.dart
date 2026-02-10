import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

import 'src/core/theme.dart';
import 'src/repositories/spaces_repository.dart';
import 'src/repositories/bookings_repository.dart';
import 'src/repositories/tickets_repository.dart';
import 'src/repositories/auth_repository.dart';
import 'src/features/auth/auth_gate.dart';
// import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // For prototype, we might not have Firebase fully config,
  // so we'll run the app. If Firebase init fails, screens will verify
  // but show loading/error.

  runApp(const LoSpaceAdminApp());
}

class LoSpaceAdminApp extends StatelessWidget {
  const LoSpaceAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) => AuthRepository(
            auth: FirebaseAuth.instance,
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<SpacesRepository>(
          create: (_) =>
              SpacesRepository(firestore: FirebaseFirestore.instance),
        ),
        Provider<BookingsRepository>(
          create: (_) =>
              BookingsRepository(firestore: FirebaseFirestore.instance),
        ),
        Provider<TicketsRepository>(
          create: (_) =>
              TicketsRepository(firestore: FirebaseFirestore.instance),
        ),
      ],
      child: MaterialApp(
        title: 'LoSpace Admin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
