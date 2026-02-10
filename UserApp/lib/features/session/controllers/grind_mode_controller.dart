import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/services/booking_service.dart';
import '../../../core/services/cafe_service.dart';
import '../../../core/models/cafe_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Simple Todo Model
class GrindTask {
  String id;
  String title;
  bool isCompleted;

  GrindTask({required this.id, required this.title, this.isCompleted = false});
}

class GrindModeController extends ChangeNotifier {
  // Services
  final BookingService _bookingService = BookingService();
  final CafeService _cafeService = CafeService();
  final String sessionId;

  // Session Data
  DateTime sessionEndTime;
  Timer? _timer;
  Duration remainingTime = Duration.zero;

  // Audio
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  List<String> playlist = [];
  int currentTrackIndex = 0;

  // Todos
  List<GrindTask> tasks = [];

  // Cafe
  List<CafeItem> cafeMenu = [];
  Map<String, int> cart = {}; // itemId -> quantity
  bool isOrdering = false;
  String? orderStatus; // null, 'preparing', 'completed'

  GrindModeController({required this.sessionId, required this.sessionEndTime}) {
    _initTimer();
    _initAudio();
    _loadCafeMenu();
  }

  // --- Timer Logic ---
  void _initTimer() {
    _updateRemainingTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    final now = DateTime.now();
    if (now.isAfter(sessionEndTime)) {
      remainingTime = Duration.zero;
      _timer?.cancel();
    } else {
      remainingTime = sessionEndTime.difference(now);
    }
    notifyListeners();
  }

  Future<void> extendSession(int minutes, double cost) async {
    try {
      await _bookingService.extendSession(sessionId, minutes, cost);
      // Optimistic update locally
      sessionEndTime = sessionEndTime.add(Duration(minutes: minutes));
      _updateRemainingTime();
      _timer?.cancel(); // Restart timer to be safe
      _initTimer();
    } catch (e) {
      debugPrint("Error extending session: $e");
      rethrow;
    }
  }

  Future<void> endSession() async {
    _timer?.cancel();
    _audioPlayer.stop();
    await _bookingService.endSession(sessionId);
  }

  // --- Cafe Logic ---
  Future<void> _loadCafeMenu() async {
    try {
      cafeMenu = await _cafeService.fetchMenu();
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading menu: $e");
    }
  }

  void addToCart(String itemId) {
    cart[itemId] = (cart[itemId] ?? 0) + 1;
    notifyListeners();
  }

  void removeFromCart(String itemId) {
    if (cart.containsKey(itemId)) {
      if (cart[itemId]! > 1) {
        cart[itemId] = cart[itemId]! - 1;
      } else {
        cart.remove(itemId);
      }
      notifyListeners();
    }
  }

  double get cartTotal {
    double total = 0;
    cart.forEach((itemId, qty) {
      final item = cafeMenu.firstWhere(
        (element) => element.id == itemId,
        orElse: () => CafeItem(
          id: '0',
          name: '',
          description: '',
          price: 0,
          imageUrl: '',
          category: '',
        ),
      );
      total += item.price * qty;
    });
    return total;
  }

  Future<void> placeOrder() async {
    if (cart.isEmpty) return;
    isOrdering = true;
    notifyListeners();

    try {
      // Create Order Object
      final userId = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
      final List<CafeOrderItem> items = [];
      cart.forEach((itemId, qty) {
        final item = cafeMenu.firstWhere((e) => e.id == itemId);
        items.add(
          CafeOrderItem(
            itemId: itemId,
            name: item.name,
            quantity: qty,
            price: item.price,
          ),
        );
      });

      final order = CafeOrder(
        orderId: '', // Set by firestore
        sessionId: sessionId,
        userId: userId,
        items: items,
        totalAmount: cartTotal,
        status: 'preparing',
        createdAt: DateTime.now(),
      );

      await _cafeService.placeOrder(order);

      cart.clear();
      orderStatus = 'preparing';

      // Auto-clear status after 5 seconds for UX demo
      Future.delayed(const Duration(seconds: 5), () {
        orderStatus = null;
        notifyListeners();
      });
    } catch (e) {
      debugPrint("Error placing order: $e");
      rethrow;
    } finally {
      isOrdering = false;
      notifyListeners();
    }
  }

  // --- Audio Logic ---
  Future<void> _initAudio() async {
    _audioPlayer.onPlayerComplete.listen((event) {
      _playNext();
    });
    // Placeholder playlist
    // playlist = ['lofi/track1.mp3', 'lofi/track2.mp3'];
  }

  Future<void> togglePlayPause() async {
    if (playlist.isEmpty) return;

    if (isPlaying) {
      await _audioPlayer.pause();
      isPlaying = false;
    } else {
      if (_audioPlayer.source == null) {
        await _audioPlayer.play(AssetSource(playlist[currentTrackIndex]));
      } else {
        await _audioPlayer.resume();
      }
      isPlaying = true;
    }
    notifyListeners();
  }

  Future<void> _playNext() async {
    if (playlist.isEmpty) return;
    currentTrackIndex = (currentTrackIndex + 1) % playlist.length;
    await _audioPlayer.play(AssetSource(playlist[currentTrackIndex]));
    isPlaying = true;
    notifyListeners();
  }

  // --- Todo Logic ---
  void addTask(String title) {
    tasks.add(GrindTask(id: DateTime.now().toString(), title: title));
    notifyListeners();
  }

  void toggleTask(String id) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      tasks[index].isCompleted = !tasks[index].isCompleted;
      notifyListeners();
    }
  }

  void removeTask(String id) {
    tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
