import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_minimizer.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_options.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_splitter.dart';
import 'package:cloud_text_to_speech/src/common/convert/input/ssml/ssml_validator.dart';
import 'package:cloud_text_to_speech/src/common/utils/helpers.dart';
import 'package:cloud_text_to_speech/src/common/utils/log.dart';

enum SsmlValidationMode { strict, warn, silent }

abstract class SsmlBase<V, O extends SsmlOptions> {
  SsmlBase({
    this.ssml,
    this.ssmlChunks,
    required this.rate,
    required this.pitch,
    this.voice,
    this.voiceId,
    required this.options,
    this.validateEnabled = true,
    this.validationMode = SsmlValidationMode.strict,
    this.validateAttributes = false,
    this.validateAttributeValues = false,
    this.allowUnknownElements = false,
    this.maxDepth,
  }) {
    if (voice == null && voiceId == null) {
      throw Exception('Either voice or voiceId must be provided.');
    }
    if (voice != null && voiceId != null) {
      throw Exception('Only voice or voiceId must be provided.');
    }
    if (ssml == null && ssmlChunks == null) {
      throw Exception('Either input or ssmlChunks must be provided.');
    }
    if (ssml != null && ssmlChunks != null) {
      throw Exception('Only input or ssmlChunks must be provided.');
    }
  }

  final String? ssml;
  final List<String>? ssmlChunks;
  final String rate;
  final String pitch;
  final V? voice;
  final String? voiceId;
  final O options;
  final bool validateEnabled;
  final SsmlValidationMode validationMode;
  final bool validateAttributes;
  final bool validateAttributeValues;
  final bool allowUnknownElements;
  final int? maxDepth;

  Map<String, List<String>> get allowedElements;

  String ssmlRootTemplate(String ssml);

  SsmlValidationResult? getValidationResult() {
    if (!validateEnabled) return null;
    final content = ssml ?? (ssmlChunks?.join(' ') ?? '');
    if (content.trim().isEmpty) return null;
    return SsmlValidator.validate(
      content,
      allowedElements,
      validateAttributes: validateAttributes,
      validateAttributeValues: validateAttributeValues,
      allowUnknownElements: allowUnknownElements,
      maxDepth: maxDepth,
    );
  }

  List<String> processedSsmlChunks() {
    if (ssmlChunks != null) {
      return ssmlChunks!.map(_processSingleSsmlChunk).toList(growable: false);
    }

    _applyValidation(ssml!);

    final sanitized = Helpers.sanitizeSsml(ssml!, allowedElements);
    final minimized = SsmlMinimizer.minimize(sanitized);
    return SsmlSplitter.split(
      minimized,
      (chunk) => ssmlRootTemplate(chunk),
      options,
      measure: inputMeasure,
    );
  }

  /// When set, [SsmlSplitter] counts input with this function.
  int Function(String value)? get inputMeasure => null;

  String _processSingleSsmlChunk(String chunk) {
    _applyValidation(chunk);

    final sanitized = Helpers.sanitizeSsml(chunk, allowedElements);
    final minimized = SsmlMinimizer.minimize(sanitized);
    return ssmlRootTemplate(minimized);
  }

  void _applyValidation(String content) {
    if (!validateEnabled) return;
    final result = SsmlValidator.validate(
      content,
      allowedElements,
      validateAttributes: validateAttributes,
      validateAttributeValues: validateAttributeValues,
      allowUnknownElements: allowUnknownElements,
      maxDepth: maxDepth,
    );
    if (result.warnings.isNotEmpty &&
        validationMode != SsmlValidationMode.silent) {
      Log.d(
        result.warnings.map((issue) => issue.message).join(', '),
        'SSML_VALIDATION_WARNING',
      );
    }
    if (result.isValid) return;
    final message =
        'SSML validation failed: ${result.errors.map((issue) => issue.message).join(', ')}';
    switch (validationMode) {
      case SsmlValidationMode.strict:
        throw Exception(message);
      case SsmlValidationMode.warn:
        Log.d(message, 'SSML_VALIDATION');
      case SsmlValidationMode.silent:
        return;
    }
  }
}
