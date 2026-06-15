import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

/// Global application state: onboarding step, navigation, preferences, and permissions.
class AppStateProvider with ChangeNotifier {
  // ─── LOGIN STATE ──────────────────────────────────────────────────
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  void logIn() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logOut() {
    _isLoggedIn = false;
    _onboardingComplete = false;
    notifyListeners();
  }

  // ─── THEME STATE ──────────────────────────────────────────────────
  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // ─── PERSISTED PREFERENCES ────────────────────────────────────────
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;
  set notificationsEnabled(bool val) {
    _notificationsEnabled = val;
    notifyListeners();
  }

  bool _sleepReminderEnabled = true;
  bool get sleepReminderEnabled => _sleepReminderEnabled;
  set sleepReminderEnabled(bool val) {
    _sleepReminderEnabled = val;
    notifyListeners();
  }

  bool _wristDetection = true;
  bool get wristDetection => _wristDetection;
  set wristDetection(bool val) {
    _wristDetection = val;
    notifyListeners();
  }

  String _selectedUnit = 'Metric';
  String get selectedUnit => _selectedUnit;
  set selectedUnit(String val) {
    _selectedUnit = val;
    notifyListeners();
  }

  TimeOfDay _sleepReminderTime = const TimeOfDay(hour: 22, minute: 30);
  TimeOfDay get sleepReminderTime => _sleepReminderTime;
  void updateSleepReminderTime(TimeOfDay time) {
    _sleepReminderTime = time;
    notifyListeners();
  }

  // ─── BLUETOOTH WEARABLE SIMULATION ────────────────────────────────
  String _connectedDevice = 'Apple Watch Series 9';
  String get connectedDevice => _connectedDevice;

  String _syncStatus = 'Synced';
  String get syncStatus => _syncStatus;

  int _deviceBattery = 85;
  int get deviceBattery => _deviceBattery;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  List<Map<String, dynamic>> _scannedDevices = [];
  List<Map<String, dynamic>> get scannedDevices => _scannedDevices;

  void startScanning() async {
    _isScanning = true;
    _scannedDevices = [];
    notifyListeners();

    // Simulate scanning for devices
    await Future.delayed(const Duration(milliseconds: 1500));
    _scannedDevices = [
      {'name': 'Apple Watch Series 9', 'signal': -54, 'battery': 85},
      {'name': 'Garmin Fenix 7', 'signal': -68, 'battery': 92},
      {'name': 'Whoop Band 4.0', 'signal': -75, 'battery': 48},
      {'name': 'Oura Ring Gen 3', 'signal': -82, 'battery': 74},
    ];
    _isScanning = false;
    notifyListeners();
  }

  void connectDevice(String name, int battery) async {
    _isScanning = false;
    _syncStatus = 'Connecting...';
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000));
    _connectedDevice = name;
    _deviceBattery = battery;
    _syncStatus = 'Synced';
    notifyListeners();
  }

  void disconnectDevice() {
    _connectedDevice = 'None';
    _syncStatus = 'Disconnected';
    _deviceBattery = 0;
    notifyListeners();
  }

  void syncDeviceData() async {
    if (_connectedDevice == 'None') return;
    _isSyncing = true;
    _syncStatus = 'Syncing...';
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 2000));
    _isSyncing = false;
    _syncStatus = 'Synced';
    _deviceBattery = (_deviceBattery - 2).clamp(1, 100);
    notifyListeners();
  }

  // ─── ONBOARDING STATE ─────────────────────────────────────────────
  int _onboardingStep = 0; 
  bool _onboardingComplete = false;
  bool _healthPermissionGranted = false;

  int get onboardingStep => _onboardingStep;
  bool get onboardingComplete => _onboardingComplete;
  bool get isOnboardingCompleted => _onboardingComplete;
  bool get healthPermissionGranted => _healthPermissionGranted;

  void nextOnboardingStep() {
    if (_onboardingStep < 3) {
      _onboardingStep++;
      notifyListeners();
    }
  }

  void resetOnboardingStep() {
    _onboardingStep = 0;
    notifyListeners();
  }

  void completeOnboarding() {
    _onboardingComplete = true;
    notifyListeners();
  }

  void grantHealthPermission() {
    _healthPermissionGranted = true;
    notifyListeners();
  }

  void skipHealthPermission() {
    _healthPermissionGranted = false;
    completeOnboarding();
  }

  // ─── NAVIGATION STATE ─────────────────────────────────────────────
  int _currentTabIndex = 0;

  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // ─── USER PROFILE ─────────────────────────────────────────────────
  UserProfile _profile = const UserProfile(name: 'Ritz', email: 'ritz@sleepeco.com');

  UserProfile get profile => _profile;

  void updateProfile(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  void updateGoals(GoalSettings goals) {
    _profile = _profile.copyWith(goals: goals);
    notifyListeners();
  }

  void updateMetrics({double? height, double? weight}) {
    _profile = _profile.copyWith(
      heightCm: height ?? _profile.heightCm,
      weightKg: weight ?? _profile.weightKg,
    );
    notifyListeners();
  }

  // ─── RESET ────────────────────────────────────────────────────────
  void resetAll() {
    _onboardingStep = 0;
    _onboardingComplete = false;
    _healthPermissionGranted = false;
    _currentTabIndex = 0;
    _profile = const UserProfile(name: 'Ritz', email: 'ritz@sleepeco.com');
    _notificationsEnabled = true;
    _sleepReminderEnabled = true;
    _wristDetection = true;
    _selectedUnit = 'Metric';
    _connectedDevice = 'Apple Watch Series 9';
    _syncStatus = 'Synced';
    _deviceBattery = 85;
    notifyListeners();
  }
}
