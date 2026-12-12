import 'dart:ui';

import 'package:cloud_text_to_speech/src/common/locale/locale_helpers.dart';
import 'package:cloud_text_to_speech/src/common/locale/locale_model.dart';
import 'package:cloud_text_to_speech/src/common/tts/tts_providers.dart';
import 'package:cloud_text_to_speech/src/universal/voices/voice_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'voice_model.g.dart';

// Fields repeat VoiceUniversal so JsonKey can map this provider's JSON.
// ignore_for_file: overridden_fields

@JsonSerializable(createToJson: false)
class VoiceMicrosoft extends VoiceUniversal {
  @override
  @JsonKey(includeToJson: false)
  String provider;
  @override
  @JsonKey(name: "VoiceType", fromJson: _toEngines, includeToJson: false)
  List<String> engines;
  @override
  @JsonKey(name: "ShortName", includeToJson: false)
  String code;
  @override
  @JsonKey(name: "DisplayName", includeToJson: false)
  String name;
  @override
  @JsonKey(name: "LocalName", includeToJson: false)
  String nativeName;
  @override
  @JsonKey(name: "Gender", includeToJson: false)
  String gender;
  @override
  @JsonKey(name: "Locale", fromJson: _toLocale, includeToJson: false)
  VoiceLocale locale;
  @JsonKey(name: "SampleRateHertz", includeToJson: false)
  String? sampleRateHertz;
  @JsonKey(name: "StyleList", includeToJson: false)
  List<String>? styleList;
  @JsonKey(name: "Status", includeToJson: false)
  String? status;
  @JsonKey(name: "WordsPerMinute", includeToJson: false)
  String? wordsPerMinute;
  @JsonKey(name: "SecondaryLocaleList", includeToJson: false)
  List<String>? secondaryLocales;

  VoiceMicrosoft(
      {this.provider = TtsProviders.microsoft,
      required this.engines,
      required this.code,
      required this.name,
      required this.nativeName,
      required this.gender,
      required this.locale,
      this.sampleRateHertz,
      this.styleList,
      this.status,
      this.wordsPerMinute,
      this.secondaryLocales})
      : super(
            provider: provider,
            engines: engines,
            code: code,
            name: name,
            nativeName: nativeName,
            gender: gender,
            locale: locale);

  factory VoiceMicrosoft.fromJson(Map<String, dynamic> json) =>
      _$VoiceMicrosoftFromJson(json);

  static List<String> _toEngines(String voiceType) {
    return [voiceType.toLowerCase()];
  }

  static VoiceLocale _toLocale(String locale) {
    List<String> localeSegments = locale.split('-');

    Locale localeObj = VoiceLocaleHelpers.segmentsToLocale(localeSegments);

    return VoiceLocaleHelpers.localeToVoiceLocale(localeObj);
  }
}
