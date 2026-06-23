import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  Future<String?> get token async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  Future<Map<String, String>> _headers() async {
    final t = await token;
    return {
      'Content-Type': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String userType = 'user',
    Map<String, dynamic>? listenerData,
  }) async {
    final body = {
      'full_name': fullName,
      'email': email,
      'password': password,
      'phone': phone,
      'user_type': userType,
      if (listenerData != null) ...listenerData,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      _token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
    }
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      _token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setInt('user_id', data['user']['id']);
      await prefs.setString('user_name', data['user']['full_name']);
      await prefs.setString('user_email', data['user']['email']);
    }
    return data;
  }

  Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse(ApiConfig.profile),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(ApiConfig.updateProfile),
      headers: await _headers(),
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getListeners({int limit = 20, int offset = 0, String? specialization}) async {
    final uri = Uri.parse(ApiConfig.listeners).replace(queryParameters: {
      'limit': limit.toString(),
      'offset': offset.toString(),
      if (specialization != null) 'specialization': specialization,
    });
    final response = await http.get(uri, headers: await _headers());
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getListenerDetail(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.listenerDetail}/$id'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getMessages(int otherUserId, {int limit = 50, int offset = 0}) async {
    final uri = Uri.parse(ApiConfig.messages).replace(queryParameters: {
      'user_id': otherUserId.toString(),
      'limit': limit.toString(),
      'offset': offset.toString(),
    });
    final response = await http.get(uri, headers: await _headers());
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> sendMessage(int receiverId, String message, {String type = 'text'}) async {
    final response = await http.post(
      Uri.parse(ApiConfig.sendMessage),
      headers: await _headers(),
      body: jsonEncode({
        'receiver_id': receiverId,
        'message': message,
        'message_type': type,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getConversations() async {
    final response = await http.get(
      Uri.parse(ApiConfig.conversations),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> initiateCall(int receiverId, String callType) async {
    final response = await http.post(
      Uri.parse(ApiConfig.initiateCall),
      headers: await _headers(),
      body: jsonEncode({
        'receiver_id': receiverId,
        'call_type': callType,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> updateCallStatus(int callId, String status, {int duration = 0}) async {
    final response = await http.post(
      Uri.parse(ApiConfig.updateCallStatus),
      headers: await _headers(),
      body: jsonEncode({
        'call_id': callId,
        'status': status,
        'duration': duration,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getCallHistory({int limit = 20, int offset = 0}) async {
    final uri = Uri.parse(ApiConfig.callHistory).replace(queryParameters: {
      'limit': limit.toString(),
      'offset': offset.toString(),
    });
    final response = await http.get(uri, headers: await _headers());
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getWalletBalance() async {
    final response = await http.get(
      Uri.parse(ApiConfig.walletBalance),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> topupWallet(double amount) async {
    final response = await http.post(
      Uri.parse(ApiConfig.walletTopup),
      headers: await _headers(),
      body: jsonEncode({'amount': amount}),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getWalletTransactions({int limit = 50, int offset = 0}) async {
    final uri = Uri.parse(ApiConfig.walletTransactions).replace(queryParameters: {
      'limit': limit.toString(),
      'offset': offset.toString(),
    });
    final response = await http.get(uri, headers: await _headers());
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> addReview(int listenerId, int rating, {String review = '', int? callId}) async {
    final response = await http.post(
      Uri.parse(ApiConfig.addReview),
      headers: await _headers(),
      body: jsonEncode({
        'listener_id': listenerId,
        'rating': rating,
        'review': review,
        if (callId != null) 'call_id': callId,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getReviews(int listenerId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.reviews}/$listenerId'),
      headers: await _headers(),
    );
    return jsonDecode(response.body);
  }
}
