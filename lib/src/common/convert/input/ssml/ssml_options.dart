class SsmlOptions {
  SsmlOptions({
    required this.defaults,
    int? splitLimit,
    this.allowedElements,
  }) : splitLimit = splitLimit ?? defaults.splitLimit;

  final SsmlOptionsDefaults defaults;
  final int splitLimit;
  final Map<String, List<String>>? allowedElements;
}

class SsmlOptionsDefaults {
  const SsmlOptionsDefaults({
    required this.splitLimit,
  });

  final int splitLimit;
}
