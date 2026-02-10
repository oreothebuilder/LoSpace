import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // Removed as unused
import '../../repositories/auth_repository.dart';
import '../../models/registration_model.dart';
import 'success_screen.dart';

class OtpScreen extends StatefulWidget {
  final String verificationId;
  final String phoneNumber;
  final bool isRegistration;
  final Registration? pendingRegistration; // Only for registration flow

  const OtpScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    required this.isRegistration,
    this.pendingRegistration,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  void _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length < 6) return;

    setState(() => _isLoading = true);
    final authRepo = context.read<AuthRepository>();

    try {
      debugPrint('OtpScreen: Signing in with verifyOtp...');
      await authRepo.verifyOtp(verificationId: widget.verificationId, otp: otp);
      debugPrint('OtpScreen: Sign in successful.');

      if (mounted) {
        if (widget.isRegistration && widget.pendingRegistration != null) {
          // If registration, save the data to Firestore
          await authRepo.submitRegistration(widget.pendingRegistration!);
          // Navigate to Success Screen
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const SuccessScreen()),
            (route) => false,
          );
        } else {
          // Login flow - Pop until root, AuthGate will handle redirection
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              'Enter the code sent to ${widget.phoneNumber}',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                letterSpacing: 8,
              ),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: '000000'),
              maxLength: 6,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verifyOtp,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.isRegistration
                            ? 'VERIFY & REGISTER'
                            : 'VERIFY & LOGIN',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
