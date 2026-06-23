import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/api_config.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _callController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<List<Map<String, dynamic>>> _onlineUsersController =
      StreamController<List<Map<String, dynamic>>>.broadcast();

  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  Stream<Map<String, dynamic>> get callStream => _callController.stream;
  Stream<List<Map<String, dynamic>>> get onlineUsersStream =>
      _onlineUsersController.stream;

  IO.Socket? get socket => _socket;

  void connect({required int userId, required String userName}) {
    _socket = IO.io(ApiConfig.socketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket!.onConnect((_) {
      print('Socket connected');
      _socket!.emit('user:online', {
        'userId': userId,
        'username': userName,
      });
    });

    _socket!.on('users:online', (data) {
      _onlineUsersController.add(List<Map<String, dynamic>>.from(data));
    });

    _socket!.on('chat:message', (data) {
      _messageController.add(Map<String, dynamic>.from(data));
    });

    _socket!.on('call:offer', (data) {
      _callController.add({
        'type': 'offer',
        ...Map<String, dynamic>.from(data),
      });
    });

    _socket!.on('call:answer', (data) {
      _callController.add({
        'type': 'answer',
        ...Map<String, dynamic>.from(data),
      });
    });

    _socket!.on('ice:candidate', (data) {
      _callController.add({
        'type': 'ice_candidate',
        ...Map<String, dynamic>.from(data),
      });
    });

    _socket!.on('call:end', (data) {
      _callController.add({
        'type': 'end',
        ...Map<String, dynamic>.from(data),
      });
    });

    _socket!.on('call:reject', (data) {
      _callController.add({
        'type': 'reject',
        ...Map<String, dynamic>.from(data),
      });
    });

    _socket!.onDisconnect((_) {
      print('Socket disconnected');
    });
  }

  void sendMessage({required int toUserId, required String message}) {
    _socket?.emit('chat:message', {
      'toUserId': toUserId,
      'message': message,
    });
  }

  void sendCallOffer({required int toUserId, required Map<String, dynamic> offer}) {
    _socket?.emit('call:offer', {
      'toUserId': toUserId,
      'offer': offer,
    });
  }

  void sendCallAnswer({required int toUserId, required Map<String, dynamic> answer}) {
    _socket?.emit('call:answer', {
      'toUserId': toUserId,
      'answer': answer,
    });
  }

  void sendIceCandidate({required int toUserId, required Map<String, dynamic> candidate}) {
    _socket?.emit('ice:candidate', {
      'toUserId': toUserId,
      'candidate': candidate,
    });
  }

  void endCall({required int toUserId}) {
    _socket?.emit('call:end', {'toUserId': toUserId});
  }

  void rejectCall({required int toUserId}) {
    _socket?.emit('call:reject', {'toUserId': toUserId});
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  void dispose() {
    _messageController.close();
    _callController.close();
    _onlineUsersController.close();
    disconnect();
  }
}
