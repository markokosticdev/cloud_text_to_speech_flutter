const String nativeProsody = 'default';

/// Wraps [inner] in prosody only for values the providers accept.
///
/// `default` means the voice's native rate and pitch. Google and Azure reject
/// that token on rate, and Polly rejects it on rate. Polly accepts
/// pitch="default", which is the same as omitting pitch.
String prosodyWrap(String rate, String pitch, String inner) {
  final attributes = <String>[];
  if (rate.isNotEmpty && rate != nativeProsody) {
    attributes.add('rate="$rate"');
  }
  if (pitch.isNotEmpty && pitch != nativeProsody) {
    attributes.add('pitch="$pitch"');
  }
  if (attributes.isEmpty) return inner;
  return '<prosody ${attributes.join(' ')}>$inner</prosody>';
}
