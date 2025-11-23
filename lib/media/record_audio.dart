import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class VoiceRecorder {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool isRecording = false;
  String? _recordedFilePath;

  Future<void> init() async {
    await _recorder.openRecorder();
  }

  Future<void> startRecording() async {
    final tempDir = await getTemporaryDirectory();
    _recordedFilePath = '${tempDir.path}/${const Uuid().v4()}.aac';

    await _recorder.startRecorder(toFile: _recordedFilePath);
    isRecording = true;
  }

  Future<String?> stopRecording() async {
    await _recorder.stopRecorder();
    isRecording = false;
    return _recordedFilePath;
  }

  void dispose() {
    _recorder.closeRecorder();
  }
}
