import 'package:cloud_text_to_speech/src/amazon/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/common/convert/process_options.dart';
import 'package:cloud_text_to_speech/src/google/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/microsoft/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_format.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_format_mapper.dart';
import 'package:cloud_text_to_speech/src/universal/audio/audio_output_stream_format.dart';
import 'package:cloud_text_to_speech/src/common/locale/locale_model.dart';
import 'package:cloud_text_to_speech/src/universal/tts/tts_params.dart';
import 'package:cloud_text_to_speech/src/universal/tts/tts_params_mapper.dart';
import 'package:cloud_text_to_speech/src/universal/voices/voice_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  VoiceUniversal sampleVoice() {
    return VoiceUniversal(
      provider: 'google',
      engines: const ['standard'],
      code: 'en-US-Standard-A',
      name: 'A',
      nativeName: 'A',
      gender: 'FEMALE',
      locale: VoiceLocale.code(code: 'en-US'),
    );
  }

  group('TtsParamsMapper', () {
    test('toGoogle maps voice, text, rate, pitch, and audio format', () {
      final u = TtsParamsUniversal(
        voice: sampleVoice(),
        text: 'Hello',
        audioFormat: AudioOutputFormatUniversal.mp3_128k,
        rate: '1.1',
        pitch: '2.0',
      );
      final g = TtsParamsMapper.toGoogle(u);
      expect(g.voice.code, 'en-US-Standard-A');
      expect(g.text, 'Hello');
      expect(g.rate, '1.1');
      expect(g.pitch, '2.0');
      expect(g.audioFormat, AudioOutputFormatGoogle.mp3);
    });

    test('toMicrosoft maps audio format for pcm 16k', () {
      final u = TtsParamsUniversal(
        voice: sampleVoice(),
        text: 'Hi',
        audioFormat: AudioOutputFormatUniversal.pcm16Bit16KhzMono,
        rate: 'default',
        pitch: 'default',
      );
      final m = TtsParamsMapper.toMicrosoft(u);
      expect(m.audioFormat, AudioOutputFormatMicrosoft.raw16Khz16BitMonoPcm);
    });

    test('toAmazon maps mp3 universal to Amazon mp3', () {
      final u = TtsParamsUniversal(
        voice: sampleVoice(),
        text: 'Hi',
        audioFormat: AudioOutputFormatUniversal.mp3_64k,
        audioStreamFormat: AudioOutputStreamFormatUniversal.mp3_64k,
        rate: 'default',
        pitch: 'default',
        processOptions: ConvertProcessOptions(processAsync: false, processLimit: 2),
      );
      final a = TtsParamsMapper.toAmazon(u);
      expect(a.audioFormat, AudioOutputFormatAmazon.mp3);
      expect(a.audioStreamFormat, AudioOutputFormatAmazon.mp3);
      expect(a.processOptions.processAsync, false);
      expect(a.processOptions.processLimit, 2);
    });

    test('a custom mapper replaces the default provider format', () {
      const mapper = AudioOutputFormatMapperUniversal(
        amazon: _customAmazonFormat,
      );
      expect(
        mapper.toAmazon(AudioOutputFormatUniversal.mp3_128k),
        'custom-mp3',
      );
      expect(
        () => AudioOutputFormatMapper.toAmazon('not-a-format'),
        throwsUnsupportedError,
      );
      expect(
        AudioOutputFormatMapper.toGoogle(AudioOutputFormatUniversal.mulaw),
        AudioOutputFormatGoogle.mulaw,
      );
      expect(AudioOutputFormatGoogle.mulaw, 'MULAW');
      expect(
        AudioOutputFormatMapper.toAmazon(AudioOutputFormatUniversal.mulaw),
        AudioOutputFormatAmazon.mulaw,
      );
    });
  });
}

String _customAmazonFormat(String universalFormat) => 'custom-mp3';
