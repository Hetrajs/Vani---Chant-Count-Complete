// ignore_for_file: avoid_print
library;

/// Run this once to create silent placeholder audio files so the app
/// doesn't crash on missing assets. Replace with real audio before release.
///
/// Usage:
///   dart run tool/create_audio_placeholders.dart
///
/// Then replace with real files:
///   assets/audio/bell.mp3   — small bell sound
///   assets/audio/conch.mp3  — shankha (conch) blow
///   assets/audio/om.mp3     — OM chant (~3 seconds)
///
/// Recommended free sources:
///   https://freesound.org/search/?q=temple+bell
///   https://freesound.org/search/?q=om+chant

import 'dart:io';

void main() {
  // Minimal valid MP3 frame — silent mono 44.1kHz
  final silentMp3 = [
    // ID3v2.3 header (10 bytes) — empty tag
    0x49, 0x44, 0x33, 0x03, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00,
    // MPEG1 Layer3 frame header (silence frame)
    0xFF, 0xFB, 0x90, 0xC0,
    // 417 bytes of silence (zeroes for the frame body)
    ...List.filled(417, 0),
  ];

  final assets = ['bell', 'conch', 'om'];
  final dir = Directory('assets/audio');

  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
    print('Created assets/audio/');
  }

  for (final name in assets) {
    final file = File('${dir.path}/$name.mp3');
    if (!file.existsSync()) {
      file.writeAsBytesSync(silentMp3);
      print('Created placeholder: ${file.path}');
    } else {
      print('Already exists (skipped): ${file.path}');
    }
  }

  print('\nDone. Replace placeholders with real audio before release.');
}
