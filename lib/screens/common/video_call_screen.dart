import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoCallScreen extends StatefulWidget {
  final String channelName; // Use appointment ID as channel name for uniqueness
  final bool isDoctor; // Optional: to customize UI if needed

  const VideoCallScreen({
    super.key,
    required this.channelName,
    this.isDoctor = false,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  late RtcEngine _engine;
  int? _remoteUid;
  bool _localVideoEnabled = true;
  bool _localAudioMuted = false;

  // Your credentials
  static const String appId = "0adb15c0a0e540538920287bd358dd48";
  static const String token = "007eJxTYBCe332p7kfic/ULws/7ryr9SjJU/C1klvKe31G4w8Xs1jMFBoPElCRD02SDRINUUxMDU2MLSyMDIwvzpBRjU4uUFBOLqawOmQ2BjAw8ereYGRkgEMxnKEktLtFNzkjMy0vNYWAAADE2IRc=";

  @override
  void initState() {
    super.initState();
    initAgora();
  }

  Future<void> initAgora() async {
    // Request permissions
    var cameraStatus = await Permission.camera.request();
    var micStatus = await Permission.microphone.request();

    if (cameraStatus.isDenied || micStatus.isDenied) {
      // Show message if denied
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Camera & Microphone permissions are required for video calls.")),
      );
      return;
    }

    if (cameraStatus.isPermanentlyDenied || micStatus.isPermanentlyDenied) {
      // Open app settings if permanently denied
      await openAppSettings();
      return;
    }

    // Proceed with Agora initialization...
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    await _engine.enableVideo();

    await _engine.joinChannel(
      token: token,
      channelId: widget.channelName,
      uid: 0,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishMicrophoneTrack: true,
        publishCameraTrack: true,
      ),
    );
  }

  @override
  void dispose() {
    _engine.leaveChannel();
    _engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Remote video (full screen)
          Center(
            child: _remoteUid != null
                ? AgoraVideoView(
              controller: VideoViewController.remote(
                rtcEngine: _engine,
                canvas: VideoCanvas(uid: _remoteUid),
                connection: const RtcConnection(channelId: ''),
              ),
            )
                : const Center(
              child: Text(
                "Waiting for the other person to join...",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),

          // Local video (small overlay)
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: 120,
                height: 160,
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mute/Unmute Audio
                  FloatingActionButton(
                    heroTag: "mute",
                    backgroundColor: _localAudioMuted ? Colors.grey : Colors.white,
                    child: Icon(
                      _localAudioMuted ? Icons.mic_off : Icons.mic,
                      color: _localAudioMuted ? Colors.white : Colors.black,
                    ),
                    onPressed: () {
                      setState(() {
                        _localAudioMuted = !_localAudioMuted;
                      });
                      _engine.muteLocalAudioStream(_localAudioMuted);
                    },
                  ),
                  const SizedBox(width: 30),

                  // End Call
                  FloatingActionButton(
                    heroTag: "end",
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.call_end, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 30),

                  // Toggle Camera
                  FloatingActionButton(
                    heroTag: "camera",
                    backgroundColor: _localVideoEnabled ? Colors.white : Colors.grey,
                    child: Icon(
                      _localVideoEnabled ? Icons.videocam : Icons.videocam_off,
                      color: _localVideoEnabled ? Colors.black : Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _localVideoEnabled = !_localVideoEnabled;
                      });
                      _engine.muteLocalVideoStream(!_localVideoEnabled);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}