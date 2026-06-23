import 'package:flutter/material.dart';

class CallControls extends StatelessWidget {
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isVideo;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onEndCall;
  final VoidCallback? onSwitchCamera;

  const CallControls({
    super.key,
    required this.isMuted,
    required this.isSpeakerOn,
    required this.isVideo,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onEndCall,
    this.onSwitchCamera,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _controlButton(
          icon: isMuted ? Icons.mic_off : Icons.mic,
          onPressed: onToggleMute,
          active: isMuted,
        ),
        const SizedBox(width: 24),
        if (isVideo && onSwitchCamera != null) ...[
          _controlButton(
            icon: Icons.flip_camera_android,
            onPressed: onSwitchCamera!,
            active: false,
          ),
          const SizedBox(width: 24),
        ],
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: Color(0xFFFF6584),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.call_end, color: Colors.white, size: 30),
            onPressed: onEndCall,
          ),
        ),
        const SizedBox(width: 24),
        _controlButton(
          icon: isSpeakerOn ? Icons.volume_up : Icons.volume_down,
          onPressed: onToggleSpeaker,
          active: isSpeakerOn,
        ),
      ],
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool active,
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
