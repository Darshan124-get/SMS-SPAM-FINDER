import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../models/spam_detector_service.dart';
import '../ui/popup_alert.dart';

/// SMS Service that handles incoming SMS and spam detection
class SmsService {
  static const MethodChannel _channel = MethodChannel('com.spamguard/sms');
  static SmsService? _instance;
  final SpamDetectorService _detector = SpamDetectorService.instance;
  bool _isMonitoring = false;
  Timer? _pollTimer;
  Function(String sender, String message, bool isSpam, double confidence)? _onSpamDetected;
  final String _prefsName = 'spam_guard_prefs';
  final String _prefsKey = 'pending_sms';

  SmsService._();

  static SmsService get instance {
    _instance ??= SmsService._();
    return _instance!;
  }

  /// Initialize SMS monitoring
  Future<void> initialize() async {
    // Load spam detector model
    await _detector.loadModel();
    
    // Set up method channel handler
    _channel.setMethodCallHandler(_handleMethodCall);
    
    // Start monitoring
    await startMonitoring();
  }

  /// Handle method calls from native Android
  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method == 'startMonitoring') {
      _startPolling();
    } else if (call.method == 'stopMonitoring') {
      _stopPolling();
    }
  }

  /// Start polling for new SMS from SharedPreferences
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _checkPendingSms();
    });
  }

  /// Stop polling
  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Check for pending SMS in SharedPreferences
  Future<void> _checkPendingSms() async {
    try {
      // Note: Android uses a different SharedPreferences instance
      // We need to use the same name as in SmsReceiver.kt
      final prefs = await SharedPreferences.getInstance();
      final pendingSms = prefs.getString(_prefsKey);
      
      if (pendingSms != null && pendingSms.isNotEmpty) {
        final lines = pendingSms.split('\n');
        
        for (String line in lines) {
          if (line.isNotEmpty) {
            final parts = line.split('|');
            if (parts.length >= 2) {
              final sender = parts[0];
              final message = parts[1];
              
              await _checkSpam(sender, message);
            }
          }
        }
        
        // Clear pending SMS
        await prefs.remove(_prefsKey);
      }
    } catch (e) {
      print('Error checking pending SMS: $e');
    }
  }

  /// Check if message is spam
  Future<void> _checkSpam(String sender, String message) async {
    try {
      final result = await _detector.predict(message);
      
      if (result.isSpam) {
        // Show popup alert
        await showSpamAlert(
          sender: sender,
          message: message,
          confidence: result.confidence,
        );
        
        // Callback if set
        _onSpamDetected?.call(sender, message, true, result.confidence);
      }
    } catch (e) {
      print('Error checking spam: $e');
    }
  }

  /// Start monitoring SMS
  Future<void> startMonitoring() async {
    if (_isMonitoring) return;
    
    try {
      await _channel.invokeMethod('startMonitoring');
      _startPolling();
      _isMonitoring = true;
    } catch (e) {
      print('Error starting SMS monitoring: $e');
    }
  }

  /// Stop monitoring SMS
  Future<void> stopMonitoring() async {
    if (!_isMonitoring) return;
    
    try {
      await _channel.invokeMethod('stopMonitoring');
      _stopPolling();
      _isMonitoring = false;
    } catch (e) {
      print('Error stopping SMS monitoring: $e');
    }
  }

  /// Set callback for spam detection
  void setOnSpamDetected(Function(String, String, bool, double) callback) {
    _onSpamDetected = callback;
  }

  /// Get monitoring status
  bool get isMonitoring => _isMonitoring;
}

