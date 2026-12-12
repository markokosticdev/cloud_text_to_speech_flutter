void assertExactlyOneInput({
  String? text,
  List<String>? textChunks,
  String? ssml,
  List<String>? ssmlChunks,
}) {
  final selected = <bool>[
    text != null,
    textChunks != null,
    ssml != null,
    ssmlChunks != null,
  ].where((present) => present).length;

  if (selected != 1) {
    throw ArgumentError(
      'Provide exactly one of text, textChunks, ssml, or ssmlChunks.',
    );
  }
}

bool inputIsSsml({
  String? ssml,
  List<String>? ssmlChunks,
}) {
  return ssml != null || ssmlChunks != null;
}
