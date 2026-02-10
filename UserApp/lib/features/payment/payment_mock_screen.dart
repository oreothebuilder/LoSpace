import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/space_model.dart';
import '../../core/providers/user_provider.dart';
import '../../core/services/booking_service.dart';
import '../home/home_screen.dart';

class PaymentMockScreen extends StatefulWidget {
  final SpaceModel space;
  final int durationHours;
  final double amount;

  const PaymentMockScreen({
    super.key,
    required this.space,
    required this.durationHours,
    required this.amount,
  });

  @override
  State<PaymentMockScreen> createState() => _PaymentMockScreenState();
}

class _PaymentMockScreenState extends State<PaymentMockScreen> {
  bool _isLoading = false;
  final BookingService _bookingService = BookingService();

  Future<void> _processPayment() async {
    setState(() => _isLoading = true);

    // Mock payment delay
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;

    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User not logged in!")));
      setState(() => _isLoading = false);
      return;
    }

    try {
      await _bookingService.createBooking(
        userId: user.userId,
        userName: user.name,
        userPhoto: user.photoUrl,
        space: widget.space,
        durationHours: widget.durationHours,
        amount: widget.amount,
      );

      if (!mounted) return;

      // Navigate to Home and clear stack
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Booking Successful! Check 'Active Session' on Home."),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment Gateway (Mock)")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.payment, size: 80, color: Colors.green),
            const SizedBox(height: 24),
            Text(
              "Pay ₹${widget.amount}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              "Booking '${widget.space.name}' for ${widget.durationHours} hours",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _isLoading ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).primaryColor,
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "PAY NOW",
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
