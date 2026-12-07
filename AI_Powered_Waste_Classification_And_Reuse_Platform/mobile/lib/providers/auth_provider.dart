import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/api_error.dart';
import '../core/storage/secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  Map<String, dynamic>? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedToken = await SecureStorage.getToken();
      final savedUser = await SecureStorage.getUser();

      if (savedToken != null && savedUser != null) {
        _token = savedToken;
        _currentUser = savedUser;
        // Verify with backend
        final response = await _apiClient.get('/auth/me');
        if (response != null && response['data'] != null) {
          _currentUser = Map<String, dynamic>.from(response['data']);
          await SecureStorage.saveUser(_currentUser!);
        }
      }
    } catch (_) {
      await logout();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiClient.post(
        '/auth/login',
        body: {'email': email, 'password': password},
        requiresAuth: false,
      );

      final data = response['data'] as Map<String, dynamic>;
      _token = data['token'] as String;
      _currentUser = Map<String, dynamic>.from(data['user']);

      await SecureStorage.saveToken(_token!);
      await SecureStorage.saveUser(_currentUser!);

      _setLoading(false);
      return true;
    } on ApiError catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Login failed. Please check network connection.');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signup(String username, String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiClient.post(
        '/auth/signup',
        body: {
          'username': username,
          'email': email,
          'password': password,
        },
        requiresAuth: false,
      );

      final data = response['data'] as Map<String, dynamic>;
      _token = data['token'] as String;
      _currentUser = Map<String, dynamic>.from(data['user']);

      await SecureStorage.saveToken(_token!);
      await SecureStorage.saveUser(_currentUser!);

      _setLoading(false);
      return true;
    } on ApiError catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Signup failed. Please check network connection.');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) {
        await _apiClient.post('/auth/logout');
      }
    } catch (_) {}

    _token = null;
    _currentUser = null;
    await SecureStorage.clearAll();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
