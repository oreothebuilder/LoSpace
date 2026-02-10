import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'controllers/grind_mode_controller.dart';
// Adjust path if needed
import '../chatbot/presentation/chatbot_screen.dart'; // Import ChatbotScreen
import 'package:flutter/services.dart';

class GrindModeScreen extends StatelessWidget {
  final String sessionId;
  final DateTime? sessionEndTime; // In real app, fetch from sessionId

  const GrindModeScreen({
    super.key,
    required this.sessionId,
    this.sessionEndTime, // Pass for now for testing
  });

  @override
  Widget build(BuildContext context) {
    // Default to 1 hour from now if not passed
    final end = sessionEndTime ?? DateTime.now().add(const Duration(hours: 1));

    return ChangeNotifierProvider(
      create: (_) =>
          GrindModeController(sessionId: sessionId, sessionEndTime: end),
      child: const _GrindModeView(),
    );
  }
}

class _GrindModeView extends StatefulWidget {
  const _GrindModeView();

  @override
  State<_GrindModeView> createState() => _GrindModeViewState();
}

class _GrindModeViewState extends State<_GrindModeView> {
  bool _canPop = false;

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<GrindModeController>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Status Bar Style
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkMode
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return PopScope(
      canPop: _canPop,
      onPopInvoked: (didPop) {
        if (didPop) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Session is active! Use 'End Session' to exit."),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Scaffold(
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatbotScreen()),
            );
          },
          backgroundColor: const Color(0xFFBCFF00),
          child: const Icon(Icons.chat_bubble_outline, color: Colors.black),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),

                      // Timer Section
                      _buildTimer(context, controller),

                      const SizedBox(height: 40),

                      // Controls Row (Add Time, Cafe, Music)
                      _buildControlGrid(context, controller),

                      const SizedBox(height: 30),

                      // Todo List Section
                      _buildTodoList(context, controller),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // End Session Button
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(
                        color: Colors.red.withOpacity(0.5),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => _confirmEndSession(context, controller),
                    child: const Text(
                      "END SESSION",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Removed Back Button and Menu Button to enforce Grind Mode focus
          Text(
            "GRIND MODE",
            style: GoogleFonts.bebasNeue(
              fontSize: 28,
              letterSpacing: 2,
              color: isDarkMode ? const Color(0xFFBCFF00) : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimer(BuildContext context, GrindModeController controller) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final duration = controller.remainingTime;
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFBCFF00).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBCFF00).withOpacity(0.1),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "$hours:$minutes",
              style: GoogleFonts.jetBrainsMono(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            Text(
              seconds,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 24,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "REMAINING",
              style: TextStyle(
                color: isDarkMode ? Colors.white54 : Colors.black54,
                letterSpacing: 2,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlGrid(
    BuildContext context,
    GrindModeController controller,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlButton(
          context,
          icon: Icons.add_alarm,
          label: "Add Time",
          onTap: () => _showAddTimeSheet(context, controller),
        ),
        _buildControlButton(
          context,
          icon: Icons.coffee,
          label: "Cafe Menu",
          onTap: () => _showCafeMenu(context, controller),
        ),
        _buildControlButton(
          context,
          icon: controller.isPlaying
              ? Icons.pause_circle_filled
              : Icons.play_circle_filled,
          label: "Lofi Beats",
          isActive: controller.isPlaying,
          onTap: () => controller.togglePlayPause(),
        ),
        _buildControlButton(
          context,
          icon: Icons.chat_bubble_outline,
          label: "Help",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatbotScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFFBCFF00)
                  : (isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[100]),
              shape: BoxShape.circle,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFFBCFF00).withOpacity(0.4),
                        blurRadius: 10,
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              color: isActive
                  ? Colors.black
                  : (isDarkMode ? Colors.white : Colors.black),
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDarkMode ? Colors.white70 : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(BuildContext context, GrindModeController controller) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF191919)
            : Colors.grey[50], // Dark grey / Light grey
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDarkMode ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "SESSION TASKS",
                style: GoogleFonts.bebasNeue(
                  fontSize: 20,
                  color: isDarkMode ? Colors.white : Colors.black,
                  letterSpacing: 1,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFFBCFF00),
                ),
                onPressed: () => _showAddTaskDialog(context, controller),
              ),
            ],
          ),
          const Divider(height: 20),
          if (controller.tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  "Stay focused. Add a task.",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final task = controller.tasks[index];
                return Dismissible(
                  key: Key(task.id),
                  onDismissed: (_) => controller.removeTask(task.id),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.black26 : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => controller.toggleTask(task.id),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: task.isCompleted
                                  ? const Color(0xFFBCFF00)
                                  : null,
                              border: Border.all(
                                color: task.isCompleted
                                    ? const Color(0xFFBCFF00)
                                    : Colors.grey,
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: task.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.black,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: Colors.grey,
                              color: task.isCompleted
                                  ? Colors.grey
                                  : (isDarkMode ? Colors.white : Colors.black),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // --- Dialogs & Sheets ---

  void _confirmEndSession(
    BuildContext context,
    GrindModeController controller,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "End Session?",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "Are you sure you want to end your grind session early?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text(
              "End Session",
              style: TextStyle(color: Colors.red),
            ),
            onPressed: () async {
              Navigator.pop(context); // Close dialog

              try {
                // Show loading indicator or toast if needed, but for now just wait
                await controller.endSession();

                if (mounted) {
                  setState(() {
                    _canPop = true;
                  });

                  // Wait for the build to complete so PopScope sees _canPop = true
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      Navigator.pop(context); // Exit Grind Mode
                    }
                  });
                }
              } catch (e) {
                // Handle error
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Failed to end session: $e")),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(
    BuildContext context,
    GrindModeController controller,
  ) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("New Task", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: textController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "What needs to be done?",
            hintStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text(
              "Add",
              style: TextStyle(color: Color(0xFFBCFF00)),
            ),
            onPressed: () {
              if (textController.text.isNotEmpty) {
                controller.addTask(textController.text);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAddTimeSheet(BuildContext context, GrindModeController controller) {
    int selectedMinutes = 60;
    double selectedPrice = 90;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF191919),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "EXTEND SESSION",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSelectableTimeOption(
                    context,
                    "30m",
                    "₹50",
                    selectedMinutes == 30,
                    () => setState(() {
                      selectedMinutes = 30;
                      selectedPrice = 50;
                    }),
                  ),
                  _buildSelectableTimeOption(
                    context,
                    "1h",
                    "₹90",
                    selectedMinutes == 60,
                    () => setState(() {
                      selectedMinutes = 60;
                      selectedPrice = 90;
                    }),
                  ),
                  _buildSelectableTimeOption(
                    context,
                    "2h",
                    "₹160",
                    selectedMinutes == 120,
                    () => setState(() {
                      selectedMinutes = 120;
                      selectedPrice = 160;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFBCFF00),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    // Mock Payment Flow
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Processing Payment...")),
                    );

                    try {
                      // Simulate payment delay
                      await Future.delayed(const Duration(seconds: 2));
                      await controller.extendSession(
                        selectedMinutes,
                        selectedPrice,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Session extended by ${selectedMinutes}m!",
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Failed to extend: $e")),
                        );
                      }
                    }
                  },
                  child: Text(
                    "Pay ₹${selectedPrice.toInt()}",
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectableTimeOption(
    BuildContext context,
    String time,
    String price,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFBCFF00).withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected ? const Color(0xFFBCFF00) : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              time,
              style: TextStyle(
                color: isSelected ? const Color(0xFFBCFF00) : Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: TextStyle(
                color: isSelected ? const Color(0xFFBCFF00) : Colors.grey,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Keep original for reference if needed, but replaced by selectable version above
  Widget _buildTimeOption(BuildContext context, String time, String price) {
    return _buildSelectableTimeOption(context, time, price, false, () {});
  }

  void _showCafeMenu(BuildContext context, GrindModeController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeNotifierProvider.value(
        value: controller,
        child: DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollController) => Consumer<GrindModeController>(
            builder: (context, ctrl, _) => Container(
              decoration: const BoxDecoration(
                color: Color(0xFF191919),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  // Header of Sheet
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[700],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "CAFE MENU",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (ctrl.orderStatus == 'preparing')
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.orange),
                                ),
                                child: const Row(
                                  children: [
                                    SizedBox(
                                      width: 8,
                                      height: 8,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.orange,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "PREPARING",
                                      style: TextStyle(
                                        color: Colors.orange,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Menu List
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: ctrl.cafeMenu.length,
                      itemBuilder: (context, index) {
                        final item = ctrl.cafeMenu[index];
                        final qty = ctrl.cart[item.id] ?? 0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.coffee,
                                  color: Colors.white54,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "₹${item.price}",
                                      style: const TextStyle(
                                        color: Color(0xFFBCFF00),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (qty == 0)
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    shape: const CircleBorder(),
                                    padding: const EdgeInsets.all(8),
                                  ),
                                  onPressed: () => ctrl.addToCart(item.id),
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.black,
                                    size: 20,
                                  ),
                                )
                              else
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove,
                                          size: 16,
                                          color: Colors.black,
                                        ),
                                        onPressed: () =>
                                            ctrl.removeFromCart(item.id),
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        padding: EdgeInsets.zero,
                                      ),
                                      Text(
                                        "$qty",
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add,
                                          size: 16,
                                          color: Colors.black,
                                        ),
                                        onPressed: () =>
                                            ctrl.addToCart(item.id),
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Cart Checkout
                  if (ctrl.cart.isNotEmpty && !ctrl.isOrdering)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFBCFF00),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => ctrl.placeOrder(),
                          child: Text(
                            "PAY ₹${ctrl.cartTotal} • ORDER NOW",
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
