import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _lowBeepPlayer = AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);
  final AudioPlayer _highBeepPlayer = AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);

  bool _initialized = false;
  Future<void>? _initFuture;

  Future<void> init() {
    if (_initialized) return Future.value();
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    try {
      final audioContext = AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {AVAudioSessionOptions.mixWithOthers},
        ),
      );

      // Configure audio context before loading sources so SoundPool is not unloaded
      await _lowBeepPlayer.setAudioContext(audioContext);
      await _highBeepPlayer.setAudioContext(audioContext);

      // Generate low beep (880 Hz, 0.15 seconds)
      final lowBytes = generateSineWav(frequency: 880.0, durationSec: 0.15, sampleRate: 22050);
      
      // Generate high beep (1760 Hz, 0.30 seconds)
      final highBytes = generateSineWav(frequency: 1760.0, durationSec: 0.30, sampleRate: 22050);

      if (kIsWeb) {
        final lowBase64 = base64Encode(lowBytes);
        final highBase64 = base64Encode(highBytes);
        
        await _lowBeepPlayer.setSource(UrlSource('data:audio/wav;base64,$lowBase64'));
        await _highBeepPlayer.setSource(UrlSource('data:audio/wav;base64,$highBase64'));
      } else {
        final supportDir = await getApplicationSupportDirectory();
        if (!await supportDir.exists()) {
          await supportDir.create(recursive: true);
        }
        
        final lowFile = File('${supportDir.path}/low_beep.wav');
        await lowFile.writeAsBytes(lowBytes);
        
        final highFile = File('${supportDir.path}/high_beep.wav');
        await highFile.writeAsBytes(highBytes);
        
        await _lowBeepPlayer.setSource(DeviceFileSource(lowFile.path));
        await _highBeepPlayer.setSource(DeviceFileSource(highFile.path));
      }
      
      // Set release mode to keep sources loaded in memory for low latency
      await _lowBeepPlayer.setReleaseMode(ReleaseMode.stop);
      await _highBeepPlayer.setReleaseMode(ReleaseMode.stop);

      _initialized = true;
    } catch (e) {
      _initFuture = null;
      debugPrint('Error initializing audio: $e');
    }
  }

  Future<void> playLowBeep() async {
    if (!_initialized) await init();
    try {
      await _lowBeepPlayer.stop();
      await _lowBeepPlayer.resume();
    } catch (e) {
      debugPrint('Error playing low beep: $e');
    }
  }

  Future<void> playHighBeep() async {
    if (!_initialized) await init();
    try {
      await _highBeepPlayer.stop();
      await _highBeepPlayer.resume();
    } catch (e) {
      debugPrint('Error playing high beep: $e');
    }
  }

  @visibleForTesting
  static Uint8List generateSineWav({
    required double frequency,
    required double durationSec,
    required int sampleRate,
  }) {
    final int numSamples = (sampleRate * durationSec).toInt();
    final int dataSize = numSamples * 2; // 16-bit = 2 bytes per sample
    final int fileSize = 44 + dataSize;

    final Uint8List buffer = Uint8List(fileSize);
    final ByteData byteData = ByteData.view(buffer.buffer);

    // RIFF Header
    buffer[0] = 0x52; // R
    buffer[1] = 0x49; // I
    buffer[2] = 0x46; // F
    buffer[3] = 0x46; // F
    
    // ChunkSize: fileSize - 8
    byteData.setUint32(4, fileSize - 8, Endian.little);
    
    // Format: "WAVE"
    buffer[8] = 0x57; // W
    buffer[9] = 0x41; // A
    buffer[10] = 0x56; // V
    buffer[11] = 0x45; // E

    // subchunk1ID: "fmt "
    buffer[12] = 0x66; // f
    buffer[13] = 0x6d; // m
    buffer[14] = 0x74; // t
    buffer[15] = 0x20; // space

    // subchunk1Size: 16
    byteData.setUint32(16, 16, Endian.little);
    
    // audioFormat: 1 (PCM)
    byteData.setUint16(20, 1, Endian.little);
    
    // numChannels: 1 (mono)
    byteData.setUint16(22, 1, Endian.little);
    
    // sampleRate
    byteData.setUint32(24, sampleRate, Endian.little);
    
    // byteRate: sampleRate * channels * bytesPerSample = sampleRate * 2
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    
    // blockAlign: channels * bytesPerSample = 2
    byteData.setUint16(32, 2, Endian.little);
    
    // bitsPerSample: 16
    byteData.setUint16(34, 16, Endian.little);

    // subchunk2ID: "data"
    buffer[36] = 0x64; // d
    buffer[37] = 0x61; // a
    buffer[38] = 0x74; // t
    buffer[39] = 0x61; // a

    // subchunk2Size: dataSize
    byteData.setUint32(40, dataSize, Endian.little);

    // Generate samples
    final double amplitude = 32767.0;
    final double angleIncrement = 2.0 * math.pi * frequency / sampleRate;

    for (int i = 0; i < numSamples; i++) {
      final double sineValue = math.sin(i * angleIncrement);
      
      // Apply linear envelope fade-in (15ms) and fade-out (15ms) to avoid clipping clicks
      double envelope = 1.0;
      final int fadeSamples = (sampleRate * 0.015).toInt();
      if (i < fadeSamples) {
        envelope = i / fadeSamples;
      } else if (i > numSamples - fadeSamples) {
        envelope = (numSamples - i) / fadeSamples;
      }
      
      final int sampleValue = (sineValue * amplitude * envelope).round().clamp(-32768, 32767);
      byteData.setInt16(44 + (2 * i), sampleValue, Endian.little);
    }

    return buffer;
  }

  void dispose() {
    _lowBeepPlayer.dispose();
    _highBeepPlayer.dispose();
  }
}
