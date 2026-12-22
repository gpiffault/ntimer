import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntimer/services/audio_service.dart';

void main() {
  test('AudioService.generateSineWav produces valid PCM WAV header and envelope', () {
    const sampleRate = 22050;
    const durationSec = 0.15;
    final expectedSamples = (sampleRate * durationSec).toInt();

    final wav = AudioService.generateSineWav(
      frequency: 880.0,
      durationSec: durationSec,
      sampleRate: sampleRate,
    );

    expect(wav.length, 44 + expectedSamples * 2);
    expect(ascii.decode(wav.sublist(0, 4)), 'RIFF');
    expect(ascii.decode(wav.sublist(8, 12)), 'WAVE');
    expect(ascii.decode(wav.sublist(12, 16)), 'fmt ');
    expect(ascii.decode(wav.sublist(36, 40)), 'data');

    final data = ByteData.sublistView(wav);
    expect(data.getUint32(4, Endian.little), wav.length - 8);
    expect(data.getUint16(20, Endian.little), 1); // PCM
    expect(data.getUint16(22, Endian.little), 1); // Mono
    expect(data.getUint32(24, Endian.little), sampleRate);
    expect(data.getUint16(34, Endian.little), 16); // 16-bit
    expect(data.getUint32(40, Endian.little), expectedSamples * 2);

    // Linear fade-in envelope starts at 0
    expect(data.getInt16(44, Endian.little), 0);
  });
}
