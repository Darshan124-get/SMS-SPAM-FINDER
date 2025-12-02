import 'package:flutter/material.dart';
import '../services/sms_service.dart';
import '../models/spam_detector_service.dart';
import 'settings_screen.dart';
import 'popup_alert.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SmsService _smsService = SmsService.instance;
  final SpamDetectorService _detector = SpamDetectorService.instance;
  bool _isMonitoring = false;
  int _spamCount = 0;
  int _totalChecked = 0;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Initialize notifications
    await initializeNotifications();
    await requestNotificationPermissions();
    
    // Initialize SMS service
    await _smsService.initialize();
    
    // Set callback for spam detection
    _smsService.setOnSpamDetected((sender, message, isSpam, confidence) {
      setState(() {
        _totalChecked++;
        if (isSpam) {
          _spamCount++;
        }
      });
    });
    
    setState(() {
      _isMonitoring = _smsService.isMonitoring;
    });
  }

  Future<void> _toggleMonitoring() async {
    if (_isMonitoring) {
      await _smsService.stopMonitoring();
    } else {
      await _smsService.startMonitoring();
    }
    setState(() {
      _isMonitoring = _smsService.isMonitoring;
    });
  }

  Future<void> _testDetection() async {
    final testMessage = "WINNER!! You have won a free iPhone. Click here to claim: http://bit.ly/fake123";
    final result = await _detector.predict(testMessage);
    
    if (mounted) {
      showSpamDialog(
        context: context,
        sender: "Test Sender",
        message: testMessage,
        confidence: result.confidence,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spam Guard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Monitoring Status',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Switch(
                          value: _isMonitoring,
                          onChanged: (value) => _toggleMonitoring(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _isMonitoring ? Icons.check_circle : Icons.cancel,
                          color: _isMonitoring ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isMonitoring ? 'Active' : 'Inactive',
                          style: TextStyle(
                            color: _isMonitoring ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Statistics Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistics',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('Spam Detected', _spamCount.toString(), Colors.red),
                        _buildStatItem('Total Checked', _totalChecked.toString(), Colors.blue),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Test Button
            ElevatedButton.icon(
              onPressed: _testDetection,
              icon: const Icon(Icons.bug_report),
              label: const Text('Test Detection'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            
            const Spacer(),
            
            // Info Text
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Spam Guard monitors incoming SMS messages and alerts you when spam is detected.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

