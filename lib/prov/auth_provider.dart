import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  // Password Visibility State
  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  bool _obscureConfirmPassword = true;
  bool get obscureConfirmPassword => _obscureConfirmPassword;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  // Register State
  String? _selectedType;
  String? get selectedType => _selectedType;

  void setSelectedType(String? value) {
    _selectedType = value;
    notifyListeners();
  }

  DateTime? _selectedBirthDate;
  DateTime? get selectedBirthDate => _selectedBirthDate;

  void setSelectedBirthDate(DateTime? date) {
    _selectedBirthDate = date;
    notifyListeners();
  }

  // Auth State
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  // Loading States
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Mock Authentication Methods
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _isAuthenticated = true;
    _setLoading(false);
    return true;
  }

  Future<bool> register({
    required String name,
    required String type,
    required DateTime? birthDate,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _setLoading(false);
    return true;
  }

  Future<bool> sendOtp(String email) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _setLoading(false);
    return true;
  }

  Future<bool> verifyOtp(String code) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _setLoading(false);
    return true;
  }

  Future<bool> resetPassword(String password, String confirmPassword) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _setLoading(false);
    return true;
  }

  void resetRegisterFields() {
    _selectedType = null;
    _selectedBirthDate = null;
    _obscurePassword = true;
    _obscureConfirmPassword = true;
  }
}
