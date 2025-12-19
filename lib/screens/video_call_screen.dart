import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../services/consultation_service.dart';

class VideoCallScreen extends StatefulWidget {
  final Consultation consultation;

  const VideoCallScreen({
    super.key,
    required this.consultation,
  });

  @override
  _VideoCallScreenState createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  RtcEngine? _engine;
  bool _isJoined = false;
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isSpeakerEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAgora();
  }

  @override
  void dispose() {
    _engine?.leaveChannel();
    _engine?.release();
    super.dispose();
  }

  Future<void> _initializeAgora() async {
    try {
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(const RtcEngineContext(
        appId: "your_agora_app_id", // Replace with your Agora App ID
      ));

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            setState(() {
              _isJoined = true;
              _isLoading = false;
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            // Handle user joined
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            // Handle user offline
          },
          onError: (ErrorCodeType err, String msg) {
            print('Agora error: $err - $msg');
            setState(() {
              _isLoading = false;
            });
          },
        ),
      );

      await _engine!.enableVideo();
      await _engine!.startPreview();
      await _engine!.joinChannel(
        token:
            "", // Use empty string for testing, or provide a token for production
        channelId: widget.consultation.id,
        uid: 0,
        options: const ChannelMediaOptions(),
      );
    } catch (e) {
      print('Error initializing Agora: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : Stack(
              children: [
                // Video view
                _buildVideoView(),

                // Top controls
                _buildTopControls(),

                // Bottom controls
                _buildBottomControls(),

                // Connection status
                if (!_isJoined) _buildConnectionStatus(),
              ],
            ),
    );
  }

  Widget _buildVideoView() {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: _isJoined
          ? AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: _engine!,
                canvas: const VideoCanvas(uid: 0),
              ),
            )
          : Container(
              color: Colors.grey[900],
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.video_call, size: 80, color: Colors.white),
                    SizedBox(height: 20),
                    Text(
                      'Connecting to consultation...',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTopControls() {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        children: [
          IconButton(
            onPressed: () => _endCall(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.consultation.doctorName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.consultation.specialty,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _isJoined ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _isJoined ? 'Connected' : 'Connecting',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: _isMuted ? Icons.mic_off : Icons.mic,
            isActive: !_isMuted,
            onPressed: _toggleMute,
          ),
          _buildControlButton(
            icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
            isActive: _isVideoEnabled,
            onPressed: _toggleVideo,
          ),
          _buildControlButton(
            icon: _isSpeakerEnabled ? Icons.volume_up : Icons.volume_down,
            isActive: _isSpeakerEnabled,
            onPressed: _toggleSpeaker,
          ),
          _buildControlButton(
            icon: Icons.call_end,
            isActive: false,
            onPressed: _endCall,
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
    Color? backgroundColor,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color:
              backgroundColor ?? (isActive ? Colors.white : Colors.grey[800]),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black : Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildConnectionStatus() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        color: Colors.black.withOpacity(0.8),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 20),
              Text(
                'Connecting to video consultation...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _engine?.muteLocalAudioStream(_isMuted);
  }

  void _toggleVideo() {
    setState(() {
      _isVideoEnabled = !_isVideoEnabled;
    });
    _engine?.muteLocalVideoStream(_isVideoEnabled);
  }

  void _toggleSpeaker() {
    setState(() {
      _isSpeakerEnabled = !_isSpeakerEnabled;
    });
    _engine?.setEnableSpeakerphone(_isSpeakerEnabled);
  }

  void _endCall() {
    _engine?.leaveChannel();
    Navigator.of(context).pop();
    // Update consultation status
    ConsultationService().endConsultation(widget.consultation.id);
  }
}
