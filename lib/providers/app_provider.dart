import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/listener_model.dart';
import '../models/call_model.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

class AppProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  UserModel? _user;
  List<ListenerModel> _listeners = [];
  List<CallModel> _callHistory = [];
  double _walletBalance = 0.0;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  List<ListenerModel> get listeners => _listeners;
  List<CallModel> get callHistory => _callHistory;
  double get walletBalance => _walletBalance;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;
  SocketService get socket => _socket;

  void setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void setError(String? e) {
    _error = e;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    setError(null);
    try {
      final data = await _api.login(email: email, password: password);
      if (data['success'] == true) {
        _user = UserModel.fromJson(data['user']);
        _socket.connect(userId: _user!.id, userName: _user!.fullName);
        await loadWalletBalance();
        setLoading(false);
        notifyListeners();
        return true;
      } else {
        setError(data['error'] ?? 'Login failed');
        setLoading(false);
        return false;
      }
    } catch (e) {
      setError('Connection error. Check server.');
      setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String userType = 'user',
    Map<String, dynamic>? listenerData,
  }) async {
    setLoading(true);
    setError(null);
    try {
      final data = await _api.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        userType: userType,
        listenerData: listenerData,
      );
      if (data['success'] == true) {
        _user = UserModel.fromJson(data['user']);
        _socket.connect(userId: _user!.id, userName: _user!.fullName);
        setLoading(false);
        notifyListeners();
        return true;
      } else {
        setError(data['error'] ?? 'Registration failed');
        setLoading(false);
        return false;
      }
    } catch (e) {
      setError('Connection error. Check server.');
      setLoading(false);
      return false;
    }
  }

  Future<void> loadProfile() async {
    try {
      final data = await _api.getProfile();
      if (data['success'] == true) {
        _user = UserModel.fromJson(data['user']);
        notifyListeners();
      }
    } catch (e) {
      print('Load profile error: $e');
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final result = await _api.updateProfile(data);
      if (result['success'] == true) {
        await loadProfile();
        return true;
      }
    } catch (e) {
      setError('Update failed');
    }
    return false;
  }

  Future<void> loadListeners({String? specialization}) async {
    try {
      final data = await _api.getListeners(specialization: specialization);
      if (data['success'] == true) {
        _listeners = (data['listeners'] as List)
            .map((e) => ListenerModel.fromJson(e))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Load listeners error: $e');
    }
  }

  Future<void> loadCallHistory() async {
    try {
      final data = await _api.getCallHistory();
      if (data['success'] == true) {
        _callHistory = (data['calls'] as List)
            .map((e) => CallModel.fromJson(e))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Load call history error: $e');
    }
  }

  Future<void> loadWalletBalance() async {
    try {
      final data = await _api.getWalletBalance();
      if (data['success'] == true) {
        _walletBalance = data['balance'] ?? 0.0;
        notifyListeners();
      }
    } catch (e) {
      print('Load wallet error: $e');
    }
  }

  Future<bool> topupWallet(double amount) async {
    try {
      final data = await _api.topupWallet(amount);
      if (data['success'] == true) {
        _walletBalance = data['balance'] ?? _walletBalance + amount;
        notifyListeners();
        return true;
      }
    } catch (e) {
      setError('Topup failed');
    }
    return false;
  }

  Future<void> logout() async {
    _socket.disconnect();
    await _api.logout();
    _user = null;
    _listeners = [];
    _callHistory = [];
    _walletBalance = 0.0;
    notifyListeners();
  }
}
