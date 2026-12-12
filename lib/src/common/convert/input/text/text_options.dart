class TextOptions {
  TextOptions({
    required this.defaults,
    int? splitLimit,
  }) : splitLimit = splitLimit ?? defaults.splitLimit;

  final TextOptionsDefaults defaults;
  final int splitLimit;
}

class TextOptionsDefaults {
  const TextOptionsDefaults({
    required this.splitLimit,
  });

  final int splitLimit;
}
