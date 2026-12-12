abstract class BaseHeader {
  ///[_type] The type of Header to use.
  ///[_value] The value assigned to the [_type].
  BaseHeader({required this._type, required this._value});

  final String _type;
  final String _value;

  String get value => _value;

  String get type => _type;

  String get headerValue;
}
