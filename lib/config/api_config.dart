class ApiConfig {
  static const String baseUrl = 'http://192.168.1.100/connectx_api';
  static const String socketUrl = 'http://192.168.1.100:3000';

  static const String register = '$baseUrl/api/register';
  static const String login = '$baseUrl/api/login';
  static const String profile = '$baseUrl/api/profile';
  static const String updateProfile = '$baseUrl/api/profile/update';
  static const String listeners = '$baseUrl/api/listeners';
  static const String listenerDetail = '$baseUrl/api/listeners';
  static const String messages = '$baseUrl/api/messages';
  static const String sendMessage = '$baseUrl/api/messages/send';
  static const String conversations = '$baseUrl/api/conversations';
  static const String markRead = '$baseUrl/api/messages/read';
  static const String initiateCall = '$baseUrl/api/calls/initiate';
  static const String updateCallStatus = '$baseUrl/api/calls/status';
  static const String callHistory = '$baseUrl/api/calls/history';
  static const String walletBalance = '$baseUrl/api/wallet/balance';
  static const String walletTopup = '$baseUrl/api/wallet/topup';
  static const String walletTransactions = '$baseUrl/api/wallet/transactions';
  static const String addReview = '$baseUrl/api/reviews/add';
  static const String reviews = '$baseUrl/api/reviews';
}
