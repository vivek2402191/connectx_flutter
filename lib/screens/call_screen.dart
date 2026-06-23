import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../services/webrtc_service.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';
import '../providers/app_provider.dart';
import 'package:provider/provider.dart';

class CallScreen extends StatefulWidget {
  final int otherUserId;
  final String otherUserName;
  final bool isVideo;
  final double listenerFee;

  const CallScreen({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
    required this.isVideo,
    this.listenerFee = 10,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final _webrtc = WebRTCService();
  final _socket = SocketService();
  final _api = ApiService();

  MediaStream? _localStream;
  MediaStream? _remoteStream;
  bool _isMuted = false;
  bool _isSpeakerOn = true;
  bool _callConnected = false;
  bool _isCaller = false;
  int _callDuration = 0;
  Timer? _timer;
  int? _callId;
  StreamSubscription? _callSub;

  @override
  void initState() {
    super.initState();
    _isCaller = true;
    _initCall();
    _listenForCallEvents();
  }

  @override
  void dispose() {
    _callSub?.cancel();
    _timer?.cancel();
    _webrtc.dispose();
    super.dispose();
  }

  Future<void> _initCall() async {
    try {
      final stream = await _webrtc.getLocalStream(isVideo: widget.isVideo);
      setState(() => _localStream = stream);

      await _webrtc.createPeerConnection(
        onRemoteStream: (stream) {
          setState(() => _remoteStream = stream);
        },
        onIceCandidate: (candidate) {
          _socket.sendIceCandidate(
            toUserId: widget.otherUserId,
            candidate: candidate,
          );
        },
      );

      final offer = await _webrtc.createOffer();
      _socket.sendCallOffer(toUserId: widget.otherUserId, offer: offer);

      final data = await _api.initiateCall(widget.otherUserId,
          widget.isVideo ? 'video' : 'audio');
      if (data['success'] == true) {
        _callId = data['call_id'];
      }
    } catch (e) {
      print('Init call error: $e');
    }
  }

  void _listenForCallEvents() {
    _callSub = _socket.callStream.listen((data) {
      if (!mounted) return;

      switch (data['type']) {
        case 'answer':
          _webrtc.setRemoteDescription(data['answer']);
          setState(() => _callConnected = true);
          _startTimer();
          break;
        case 'ice_candidate':
          _webrtc.addIceCandidate(data['candidate']);
          break;
        case 'end':
          _endCall();
          break;
        case 'reject':
          Navigator.pop(context);
          break;
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _callDuration++);
      }
    });
  }

  String get _formattedDuration {
    final mins = _callDuration ~/ 60;
    final secs = _callDuration % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _endCall() async {
    _timer?.cancel();
    _socket.endCall(toUserId: widget.otherUserId);

    if (_callId != null) {
      await _api.updateCallStatus(_callId!, 'completed',
          duration: _callDuration);
    }

    _webrtc.stopLocalStream();
    _webrtc.stopRemoteStream();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _toggleMute() {
    _localStream?.getAudioTracks().forEach((track) {
      track.enabled = !track.enabled;
    });
    setState(() => _isMuted = !_isMuted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (_remoteStream != null)
            RTCVideoView(
              _remoteStream!,
              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              mirror: false,
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF6C63FF),
                    Color(0xFF8B7FFF),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white24,
                      child: Text(
                        widget.otherUserName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.otherUserName,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _callConnected ? 'Connected' : 'Calling...',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    if (_callConnected) ...[
                      const SizedBox(height: 4),
                      Text(
                        _formattedDuration,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (_localStream != null && _remoteStream != null)
            Positioned(
              top: 60,
              right: 20,
              child: Container(
                width: 100,
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: RTCVideoView(
                    _localStream!,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                    mirror: true,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _callControl(
                  icon: _isMuted ? Icons.mic_off : Icons.mic,
                  onPressed: _toggleMute,
                  active: _isMuted,
                ),
                const SizedBox(width: 24),
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF6584),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.call_end, color: Colors.white, size: 30),
                    onPressed: _endCall,
                  ),
                ),
                const SizedBox(width: 24),
                _callControl(
                  icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                  onPressed: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
                  active: _isSpeakerOn,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _callControl({
    required IconData icon,
    required VoidCallback onPressed,
    bool active = false,
  }) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: active ? Colors.white24 : Colors.white38,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 24),
        onPressed: onPressed,
      ),
    );
  }
}
