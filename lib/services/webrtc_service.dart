import 'dart:async';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class WebRTCService {
  static final WebRTCService _instance = WebRTCService._internal();
  factory WebRTCService() => _instance;
  WebRTCService._internal();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  MediaStream? get localStream => _localStream;
  MediaStream? get remoteStream => _remoteStream;

  final StreamController<Map<String, dynamic>> _candidateController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get candidateStream => _candidateController.stream;

  Future<MediaStream> getLocalStream({bool isVideo = true}) async {
    final mediaConstraints = <String, dynamic>{
      'audio': true,
      'video': isVideo
          ? {'facingMode': 'user', 'width': 640, 'height': 480}
          : false,
    };

    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    return _localStream!;
  }

  Future<RTCPeerConnection> createPeerConnection({
    required void Function(MediaStream stream) onRemoteStream,
    required void Function(Map<String, dynamic> candidate) onIceCandidate,
  }) async {
    final configuration = <String, dynamic>{
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
        {'urls': 'stun:stun1.l.google.com:19302'},
      ],
    };

    _peerConnection = await createPeerConnection(configuration);

    _peerConnection!.onIceCandidate = (candidate) {
      onIceCandidate(candidate.toMap());
    };

    _peerConnection!.onTrack = (event) {
      if (event.track.kind == 'video' || event.track.kind == 'audio') {
        _remoteStream = event.streams[0];
        onRemoteStream(_remoteStream!);
      }
    };

    _peerConnection!.onIceConnectionState = (state) {
      print('ICE Connection State: $state');
    };

    if (_localStream != null) {
      for (final track in _localStream!.getTracks()) {
        await _peerConnection!.addTrack(track, _localStream!);
      }
    }

    return _peerConnection!;
  }

  Future<Map<String, dynamic>> createOffer() async {
    if (_peerConnection == null) throw Exception('Peer connection not created');

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);
    return offer.toMap();
  }

  Future<Map<String, dynamic>> createAnswer() async {
    if (_peerConnection == null) throw Exception('Peer connection not created');

    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);
    return answer.toMap();
  }

  Future<void> setRemoteDescription(Map<String, dynamic> description) async {
    if (_peerConnection == null) throw Exception('Peer connection not created');

    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(description['sdp'], description['type']),
    );
  }

  Future<void> addIceCandidate(Map<String, dynamic> candidate) async {
    if (_peerConnection == null) throw Exception('Peer connection not created');

    await _peerConnection!.addCandidate(
      RTCIceCandidate(candidate['candidate'], candidate['sdpMid'], candidate['sdpMLineIndex']),
    );
  }

  void toggleMute() {
    _localStream?.getAudioTracks().forEach((track) {
      track.enabled = !track.enabled;
    });
  }

  void toggleSpeaker(bool isSpeaker) {
    // Handled by native platform
  }

  void switchCamera() {
    if (_localStream != null) {
      Helper.switchCamera(_localStream!.getVideoTracks()[0]);
    }
  }

  void stopLocalStream() {
    _localStream?.getTracks().forEach((track) => track.stop());
    _localStream = null;
  }

  void stopRemoteStream() {
    _remoteStream?.getTracks().forEach((track) => track.stop());
    _remoteStream = null;
  }

  void dispose() {
    _candidateController.close();
    stopLocalStream();
    stopRemoteStream();
    _peerConnection?.close();
    _peerConnection = null;
  }
}
