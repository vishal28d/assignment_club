


import 'dart:io';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sound_stream/sound_stream.dart';
import '../state/experience_state.dart';

class OnboardingQuestionScreen extends ConsumerStatefulWidget {
  const OnboardingQuestionScreen({super.key});

  @override
  ConsumerState<OnboardingQuestionScreen> createState() =>
      _OnboardingQuestionScreenState();
}

class _OnboardingQuestionScreenState
    extends ConsumerState<OnboardingQuestionScreen> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late final RecorderController _recorderController;
  bool _isRecording = false;
  String? _audioPath;
  String? _videoPath;
  final ImagePicker _picker = ImagePicker();

  late AnimationController _waveController;
  List<double> _waveHeights = List.generate(30, (i) => Random().nextDouble());
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _recorderController = RecorderController()
      ..androidEncoder = AndroidEncoder.aac
      ..androidOutputFormat = AndroidOutputFormat.mpeg4;

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() {
        setState(() {
          _waveHeights = List.generate(
            30,
            (i) => (sin((DateTime.now().millisecondsSinceEpoch / 200) + i * 0.5)
                    .abs()) *
                1.0,
          );
        });
      });

    _controller.text = ref.read(onboardStateProvider).text;
    _audioPath = ref.read(onboardStateProvider).audioPath;
    _videoPath = ref.read(onboardStateProvider).videoPath;
  }

  @override
  void dispose() {
    _recorderController.dispose();
    _waveController.dispose();
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<String> _getTempFilePath(String ext) async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/onboard_${DateTime.now().millisecondsSinceEpoch}.$ext';
  }

  Future<void> _startRecording() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) return;
    final path = await _getTempFilePath('m4a');
    await _recorderController.record(path: path);

    setState(() {
      _isRecording = true;
      _audioPath = path;
      _elapsedSeconds = 0;
    });

    _waveController.repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  Future<void> _stopRecording({bool save = true}) async {
    if (!_isRecording) return;
    await _recorderController.stop();

    _waveController.stop();
    _timer?.cancel();

    setState(() => _isRecording = false);

    if (!save && _audioPath != null) {
      final file = File(_audioPath!);
      if (file.existsSync()) file.deleteSync();
      _audioPath = null;
    }

    ref.read(onboardStateProvider.notifier).setAudio(_audioPath);
  }

  Future<void> _pickVideo() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return;
    final XFile? file = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 60),
    );
    if (file == null) return;
    setState(() => _videoPath = file.path);
    ref.read(onboardStateProvider.notifier).setVideo(_videoPath);
  }

  void _deleteAudio() {
    if (_audioPath != null) {
      final f = File(_audioPath!);
      if (f.existsSync()) f.deleteSync();
    }
    _audioPath = null;
    ref.read(onboardStateProvider.notifier).setAudio(null);
    setState(() {});
  }

  void _deleteVideo() {
    if (_videoPath != null) {
      final f = File(_videoPath!);
      if (f.existsSync()) f.deleteSync();
    }
    _videoPath = null;
    ref.read(onboardStateProvider.notifier).setVideo(null);
    setState(() {});
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Onboarding Question",
          style: TextStyle(color: Colors.white),
        ),
        leading: GestureDetector(child: const Icon(Icons.arrow_back, color: Colors.white,   ) , onTap: ()=> Navigator.pop(context) , ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("02",
                style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Why do you want to host with us?",
                style: TextStyle(
                    color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
              "Tell us about your intent and what motivates you to create experiences.",
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 24),

            // Text Field
            TextField(
              controller: _controller,
              maxLength: 600,
              maxLines: 6,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "/ Start typing here",
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.black,
                counterStyle: const TextStyle(color: Colors.white30),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white),
                ),
              ),
              onChanged: (v) =>
                  ref.read(onboardStateProvider.notifier).setText(v),
            ),
            const SizedBox(height: 16),

            // Audio + Video Buttons
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isRecording
                        ? Icons.stop_circle_outlined
                        : Icons.mic_none_rounded,
                    color: _isRecording ? Colors.redAccent : Colors.white,
                    size: 28,
                  ),
                  onPressed: () async {
                    if (_isRecording) {
                      await _stopRecording(save: true);
                    } else {
                      await _startRecording();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.videocam_outlined,
                      color: Colors.white, size: 28),
                  onPressed: _pickVideo,
                ),
              ],
            ),

            //  Custom Real-Time Audio Waveform
          // Real Audio Waveform Card (Blue + Real-Time)
                if (_isRecording)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Blue check icon
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF4A6CFF),
                          ),
                          child: const Icon(Icons.check, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 12),

                        // Recording label + waveform
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Recording Audio...",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 40,
                                child: AudioWaveforms(
                                  enableGesture: false,
                                  size: const Size(double.infinity, 40),
                                  recorderController: _recorderController,
                                  waveStyle: const WaveStyle(
                                    waveColor: Color(0xFF4A6CFF),
                                    extendWaveform: true,
                                    showMiddleLine: false,
                                    waveCap: StrokeCap.round,
                                    spacing: 4,
                                    showBottom: false,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Timer
                        Text(
                          _formatDuration(_elapsedSeconds),
                          style: const TextStyle(
                            color: Color(0xFF4A6CFF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),




            // If audio recorded
            if (_audioPath != null && !_isRecording)
              ListTile(
                leading: const Icon(Icons.audiotrack, color: Colors.white70),
                title: const Text('Audio recorded',
                    style: TextStyle(color: Colors.white)),
                subtitle: Text(
                  _audioPath!.split('/').last,
                  style: const TextStyle(color: Colors.white54),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: _deleteAudio,
                ),
              ),

            // If video recorded
            if (_videoPath != null)
              ListTile(
                leading:
                    const Icon(Icons.videocam, color: Colors.white70, size: 28),
                title: const Text('Video recorded',
                    style: TextStyle(color: Colors.white)),
                subtitle: Text(
                  _videoPath!.split('/').last,
                  style: const TextStyle(color: Colors.white54),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: _deleteVideo,
                ),
              ),

            const Spacer(),

            // Next Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final state = ref.read(onboardStateProvider);
                  debugPrint(
                      'Final Onboard state: text=${state.text}, audio=${state.audioPath}, video=${state.videoPath}');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Onboarding state saved'),
                    ),
                  );
                },
                child: Image.asset('assets/images/next_button.png', fit: BoxFit.contain,) ,
                //  const Text(
                //   "Next",
                //   style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
                // ),
                
              ),
            ),
          ],
        ),
      ),
    );
  }
}



/// Custom Real-Time Waveform Painter

class _AudioWavePainter extends CustomPainter {
  final List<double> amplitudes; 

  _AudioWavePainter(this.amplitudes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final barCount = amplitudes.length;
    final barWidth = size.width / (barCount * 1.5);
    final midY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth * 1.5);
      final normalized = amplitudes[i].clamp(0.0, 1.0);
      final barHeight = max(2.0, normalized * size.height * 0.8);
      final topY = midY - barHeight / 2;
      final bottomY = midY + barHeight / 2;

      final rRect = RRect.fromLTRBR(
        x,
        topY,
        x + barWidth,
        bottomY,
        const Radius.circular(3),
      );
      canvas.drawRRect(rRect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AudioWavePainter oldDelegate) =>
      oldDelegate.amplitudes != amplitudes;
}

class RealAudioWaveform extends StatefulWidget {
  const RealAudioWaveform({Key? key}) : super(key: key);

  @override
  State<RealAudioWaveform> createState() => _RealAudioWaveformState();
}

class _RealAudioWaveformState extends State<RealAudioWaveform> {
  final RecorderStream _recorder = RecorderStream();
  List<double> _amplitudes = List.filled(60, 0.0);
  StreamSubscription<List<int>>? _audioStream;

  @override
  void initState() {
    super.initState();
    _initMic();
  }

  Future<void> _initMic() async {
    await _recorder.initialize();
    _audioStream = _recorder.audioStream.listen((data) {
  
      double avg = data.fold(0, (a, b) => a + b.abs()) / data.length;
      double normalized = (avg / 128).clamp(0.0, 1.0);

      setState(() {
        _amplitudes.add(normalized);
        if (_amplitudes.length > 60) _amplitudes.removeAt(0);
      });
    });

    await _recorder.start();
  }

  @override
  void dispose() {
    _audioStream?.cancel();
    _recorder.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AudioWavePainter(_amplitudes),
      size: const Size(double.infinity, 40),
    );
  }
}
