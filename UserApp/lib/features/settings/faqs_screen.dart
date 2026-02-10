import 'package:flutter/material.dart';

class FaqsScreen extends StatelessWidget {
  const FaqsScreen({super.key});

  final List<Map<String, String>> _faqs = const [
    {
      "question": "How do I book a space?",
      "answer":
          "To book a space, simply browse the home screen map or list, select a space you like, choose your date and time, and proceed to payment.",
    },
    {
      "question": "Can I cancel my booking?",
      "answer":
          "Yes, you can cancel your booking up to 24 hours before the scheduled time for a full refund. Please check our cancellation policy for more details.",
    },
    {
      "question": "What payment methods are supported?",
      "answer":
          "We support major credit/debit cards, digital wallets, and UPI payments.",
    },
    {
      "question": "How do I contact support?",
      "answer":
          "You can contact support via the 'Help and support' option in the Settings menu, or email us at support@lospace.com.",
    },
    {
      "question": "Is my personal information safe?",
      "answer":
          "Absolutely. We use industry-standard encryption to protect your personal and payment information.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "FAQs",
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _faqs.length,
        itemBuilder: (context, index) {
          return Card(
            color: Theme.of(context).cardColor,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Theme.of(context).dividerColor.withOpacity(0.1),
              ),
            ),
            child: ExpansionTile(
              title: Text(
                _faqs[index]["question"]!,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Text(
                    _faqs[index]["answer"]!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
