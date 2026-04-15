import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/models.dart';

class FeedingProvider with ChangeNotifier {
  String _baseUrl = 'http://10.0.1.163:5000/api';
  http.Client? _httpClient;
  Timer? _pollingTimer;

  // State
  double _currentWeight = 0.0;
  double _targetWeight = 250.0;
  bool _isFeeding = false;
  bool _isConnected = false;
  List<String> _logs = [];
  double _hopperLevel = 78.0; // Percentage

  // Functional State
  List<FeedingSchedule> _schedules = [];
  List<FeedingHistory> _history = [];

  FeedingProvider() {
    _httpClient = http.Client();
    _startPolling();
    _initialSync();
  }

  // Getters
  double get currentWeight => _currentWeight;
  double get targetWeight => _targetWeight;
  bool get isFeeding => _isFeeding;
  bool get isConnected => _isConnected;
  double get hopperLevel => _hopperLevel;
  List<String> get logs => List.unmodifiable(_logs);
  List<FeedingSchedule> get schedules => _schedules;
  List<FeedingHistory> get history => _history;
  String get baseUrl => _baseUrl;

  double get totalFedToday {
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    return _history
        .where((h) => h.timestamp.startsWith(todayStr))
        .fold(0.0, (sum, item) => sum + (item.amount / 1000)); // kg
  }

  double get progress => _targetWeight > 0 ? (_currentWeight / _targetWeight).clamp(0.0, 1.0) : 0;

  // Initial Sync from Backend
  void _initialSync() async {
    await fetchSchedules();
    await fetchHistory();
  }

  Future<void> fetchSchedules() async {
    try {
      final response = await _httpClient!.get(Uri.parse('$_baseUrl/schedules'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _schedules = data.map((item) => FeedingSchedule.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      _addLog('⚠️ Backend Sync: Schedules Unavailable');
    }
  }

  Future<void> fetchHistory() async {
    try {
      final response = await _httpClient!.get(Uri.parse('$_baseUrl/history'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _history = data.map((item) => FeedingHistory.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      _addLog('⚠️ Backend Sync: History Unavailable');
    }
  }

  Future<void> saveSchedules() async {
    try {
      final response = await _httpClient!.post(
        Uri.parse('$_baseUrl/schedules'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(_schedules.map((s) => s.toJson()).toList()),
      );
      if (response.statusCode == 200) {
        _addLog('✅ Schedules Updated');
      }
    } catch (e) {
      _addLog('❌ Sync Failed');
    }
  }

  // Schedule Management
  void addSchedule(FeedingSchedule schedule) {
    _schedules.add(schedule);
    notifyListeners();
    saveSchedules();
  }

  void removeSchedule(String id) {
    _schedules.removeWhere((s) => s.id == id);
    notifyListeners();
    saveSchedules();
  }

  void toggleSchedule(String id) {
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index != -1) {
      final old = _schedules[index];
      _schedules[index] = FeedingSchedule(
        id: old.id,
        time: old.time,
        amount: old.amount,
        label: old.label,
        isEnabled: !old.isEnabled,
      );
      notifyListeners();
      saveSchedules();
    }
  }

  void updateBaseUrl(String url) {
    _baseUrl = url.trim();
    if (_baseUrl.endsWith('/')) _baseUrl = _baseUrl.substring(0, _baseUrl.length - 1);
    if (!_baseUrl.endsWith('/api')) _baseUrl = '$_baseUrl/api';
    
    _addLog('🌐 URL: $_baseUrl');
    _isConnected = false;
    _startPolling();
    _initialSync();
    notifyListeners();
  }

  void _addLog(String message) {
    final time = DateFormat('HH:mm:ss').format(DateTime.now());
    _logs.insert(0, '[$time] $message');
    if (_logs.length > 50) _logs.removeLast();
    notifyListeners();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _updateStatus();
    });
  }

  Future<void> _updateStatus() async {
    try {
      final response = await _httpClient!
          .get(Uri.parse('$_baseUrl/status'))
          .timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final newWeight = (data['weight'] as num).toDouble();
        final newIsFeeding = data['isFeeding'] as bool;

        if (!_isConnected) {
          _isConnected = true;
          _addLog('✅ Online');
        }

        if (_isFeeding && !newIsFeeding) {
          _addLog('🎉 Delivered: $_currentWeight g');
          fetchHistory();
        }

        _currentWeight = newWeight;
        _isFeeding = newIsFeeding;
        notifyListeners();
      }
    } catch (e) {
      if (_isConnected) {
        _isConnected = false;
        _addLog('❌ Syncing...');
        notifyListeners();
      }
    }
  }

  Future<bool> testConnection() async {
    _addLog('🔍 Testing connection...');
    _initialSync();
    try {
      final response = await _httpClient!
          .get(Uri.parse('${_baseUrl.replaceAll('/api', '')}/api/health'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        _addLog('✅ Live Connection Confirmed');
        return true;
      }
    } catch (e) {}
    _addLog('❌ Connection Refused');
    return false;
  }

  void setWeight(double value) {
    _targetWeight = value;
    notifyListeners();
  }

  Future<void> toggleFeeding() async {
    if (_isFeeding) await _stopFeeding();
    else {
      if (_targetWeight <= 0) {
        _addLog('⚠️ Target weight required');
        return;
      }
      await _startFeeding();
    }
  }

  Future<void> _startFeeding() async {
    _addLog('▶️ Triggering manual feed...');
    _isFeeding = true;
    notifyListeners();
    try {
      await _httpClient!.post(
        Uri.parse('$_baseUrl/feed'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'targetWeight': _targetWeight}),
      );
    } catch (e) {
      _isFeeding = false;
      notifyListeners();
    }
  }

  Future<void> _stopFeeding() async {
    _addLog('⏹️ Cancelling feed...');
    _isFeeding = false;
    notifyListeners();
    try {
      await _httpClient!.post(Uri.parse('$_baseUrl/stop'));
    } catch (e) {}
  }

  Future<void> tareScale() async {
    _addLog('⚖️ Calibrating: Tare...');
    try {
      await _httpClient!.post(Uri.parse('$_baseUrl/tare'));
    } catch (e) {}
  }

  Future<void> calibrate(double knownWeight) async {
    _addLog('⚖️ Calibrating with ${knownWeight}g...');
    try {
      // First, get raw reading? Actually, we'll let the backend handle it or simplify:
      // We assume the NodeMCU is already offset correctly.
      // We calculate: NewFactor = (CurrentRaw / knownWeight)
      // Since NodeMCU currently does: Weight = (Raw - Offset) / Factor
      // If we want Weight to be 'knownWeight', then Factor = (Raw - Offset) / knownWeight
      
      // For now, I'll implement a simple 'SET_SCALE' command that the user can trigger.
      // A more automatic way:
      await _httpClient!.post(
        Uri.parse('$_baseUrl/calibrate'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'knownWeight': knownWeight}),
      );
      _addLog('✅ Calibration trigger sent');
    } catch (e) {
      _addLog('❌ Calibration failed');
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _httpClient?.close();
    super.dispose();
  }
}

