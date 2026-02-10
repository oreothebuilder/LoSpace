import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/auth_service.dart';
import '../../core/providers/theme_provider.dart';
import 'referral_screen.dart';
import 'static_content_screen.dart';
import 'faqs_screen.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final AuthService authService = AuthService();
    final isDark = themeProvider.isDarkMode;

    const String dummyTerms = """
1. Introduction
Welcome to LoSpace. By using our app, you agree to these terms.

2. Booking and Cancellation
All bookings are subject to availability. Cancellations must be made at least 24 hours in advance.

3. User Conduct
Users are expected to treat spaces and hosts with respect. Any damage caused will be charged to the user.

4. Liability
LoSpace is not liable for any personal injury or loss of property occurring at the booked space.

5. Changes to Terms
We reserve the right to modify these terms at any time.
""";

    const String dummyPrivacy = """
1. Data Collection
We collect personal information such as name, email, and payment details to provide our services.

2. Data Usage
Your data is used to process bookings, improve our app, and communicate with you.

3. Data Sharing
We do not sell your data to third parties. We may share data with service providers (e.g., payment processors) as necessary.

4. Security
We implement security measures to protect your data.

5. Your Rights
You have the right to access, correct, or delete your personal data.
""";

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor:
            Theme.of(context).appBarTheme.backgroundColor ??
            (isDark ? Colors.black : Colors.white),
        title: Text(
          "Settings",
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        children: [
          _buildSettingsItem(
            context,
            icon: Icons.person_outline,
            title: "Profile",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          _buildSettingsItem(
            context,
            icon: Icons.confirmation_number_outlined,
            title: "Tickets",
            onTap: () {},
          ),
          _buildSettingsItem(
            context,
            icon: Icons.brightness_6_outlined,
            title: "Light/Dark mode",
            trailing: Switch(
              value: themeProvider.isDarkMode,
              activeThumbColor: const Color(0xFFBCFF00),
              activeTrackColor: Colors.grey[800],
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),
          _buildSettingsItem(
            context,
            icon: Icons.account_balance_wallet_outlined,
            title: "Wallet",
            onTap: () {},
          ),
          _buildSettingsItem(
            context,
            icon: Icons.people_outline,
            title: "Referral",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReferralScreen()),
              );
            },
          ),
          const Divider(color: Colors.grey, height: 30),
          _buildSettingsItem(
            context,
            icon: Icons.help_outline,
            title: "Help and support",
            onTap: () {},
          ),
          _buildSettingsItem(
            context,
            icon: Icons.description_outlined,
            title: "Terms and conditions",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StaticContentScreen(
                    title: "Terms and Conditions",
                    content: dummyTerms,
                  ),
                ),
              );
            },
          ),
          _buildSettingsItem(
            context,
            icon: Icons.question_answer_outlined,
            title: "FAQs",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FaqsScreen()),
              );
            },
          ),
          _buildSettingsItem(
            context,
            icon: Icons.privacy_tip_outlined,
            title: "Privacy policy",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StaticContentScreen(
                    title: "Privacy Policy",
                    content: dummyPrivacy,
                  ),
                ),
              );
            },
          ),
          const Divider(color: Colors.grey, height: 30),
          _buildSettingsItem(
            context,
            icon: Icons.logout,
            title: "Logout",
            titleColor: Colors.redAccent,
            iconColor: Colors.redAccent,
            onTap: () async {
              await authService.signOut();
              // Navigation will be handled by AuthWrapper stream in main.dart
            },
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              "Version 1.0.0",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
    Color? titleColor,
    Color? iconColor,
  }) {
    final themeColor = Theme.of(context).textTheme.bodyMedium?.color;
    return ListTile(
      leading: Icon(icon, color: iconColor ?? themeColor),
      title: Text(
        title,
        style: TextStyle(color: titleColor ?? themeColor, fontSize: 16),
      ),
      trailing:
          trailing ??
          const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
    );
  }
}
