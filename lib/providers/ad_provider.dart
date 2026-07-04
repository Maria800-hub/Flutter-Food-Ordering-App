import 'dart:async'; // ✅ ADD THIS AT THE TOP
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ad_model.dart';

class AdProvider extends ChangeNotifier {
  AdConfig _config = AdConfig();
  bool _isShowing = false;
  Timer? _timer;
  int _secondsElapsed = 0;

  AdConfig get config => _config;
  bool get isShowing => _isShowing;
  int get secondsElapsed => _secondsElapsed;

  AdProvider() {
    _listenToConfigChanges();
  }

  // ✅ Listen to Firestore config changes
  void _listenToConfigChanges() {
    FirebaseFirestore.instance
        .collection('config')
        .doc('ad_settings')
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        _config = AdConfig.fromMap(data);
        _restartTimer();
        notifyListeners();
      }
    });
  }

  // ✅ Start timer
  void _startTimer() {
    _timer?.cancel();
    _secondsElapsed = 0;

    if (!_config.isEnabled) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsElapsed++;

      // Check if should show ad
      if (_secondsElapsed >= _config.showAfterSeconds) {
        _showAd();
        _secondsElapsed = 0;
      }

      notifyListeners();
    });
  }

  void _restartTimer() {
    _timer?.cancel();
    _startTimer();
  }

  // ✅ Show ad
  void _showAd() {
    if (_isShowing) return;
    _isShowing = true;
    notifyListeners();

    // Auto-hide after duration
    Future.delayed(Duration(seconds: _config.durationSeconds), () {
      _isShowing = false;
      notifyListeners();
    });
  }

  // ✅ Manual show ad (from admin)
  void triggerAd() {
    if (!_config.isEnabled) return;
    _showAd();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
