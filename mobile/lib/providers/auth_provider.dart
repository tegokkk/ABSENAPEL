import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/exceptions.dart';
import '../core/storage.dart';
import '../models/user_model.dart';

enum AuthStatus { initial, checking, authenticated, unauthenticated }

class AuthProvider with ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;

  /// Check persisted session on app launch
  Future<void> checkAuth() async {
    _status = AuthStatus.checking;
    notifyListeners();

    try {
      final savedToken = await StorageService.getToken();
      final savedUserJson = await StorageService.getUser();

      if (savedToken != null && savedToken.isNotEmpty && savedUserJson != null) {
        _token = savedToken;
        _user = UserModel.fromJson(savedUserJson);
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Perform login
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiClient.post(
        '/api/login',
        body: {
          'username': username.trim(),
          'password': password,
        },
        requiresAuth: false,
      );

      if (res != null && res['token'] != null && res['user'] != null) {
        final userModel = UserModel.fromJson(res['user']);

        // Check role restriction as per PRD FR-01 & Scope:
        // Mobile app is designed for Mahasiswa. Admin uses Web.
        if (userModel.isAdmin) {
          throw ApiException(
            'Akun admin tidak diperkenankan login di aplikasi mobile. Silakan gunakan Web Dashboard.',
            statusCode: 403,
          );
        }

        _token = res['token'].toString();
        _user = userModel;

        await StorageService.saveToken(_token!);
        await StorageService.saveUser(res['user']);

        _status = AuthStatus.authenticated;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        throw ApiException('Respons login dari server tidak lengkap.');
      }
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan tidak terduga: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch latest user profile from server
  Future<void> refreshProfile() async {
    if (!isAuthenticated) return;
    try {
      final res = await ApiClient.get('/api/profile');
      if (res is Map<String, dynamic>) {
        _user = UserModel.fromJson(res);
        await StorageService.saveUser(res);
        notifyListeners();
      }
    } catch (_) {
      // Keep cached user if offline
    }
  }

  /// Update authenticated user's own profile fields
  Future<bool> updateProfile({
    String? email,
    String? noHp,
    String? alamat,
    String? profilePicture,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = <String, dynamic>{
        'email': email?.trim(),
        'no_hp': noHp?.trim(),
        'alamat': alamat?.trim(),
      };
      if (profilePicture != null) {
        body['profile_picture'] = profilePicture;
      }

      final res = await ApiClient.put('/api/profile', body: body);
      if (res != null && res['user'] is Map<String, dynamic>) {
        final userMap = res['user'] as Map<String, dynamic>;
        _user = UserModel.fromJson(userMap);
        await StorageService.saveUser(userMap);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        throw ApiException('Gagal memperbarui profil.');
      }
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan profil: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await StorageService.clearAuth();
    _token = null;
    _user = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

