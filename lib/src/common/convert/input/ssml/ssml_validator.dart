import 'package:xml/xml.dart';

class SsmlValidationOptions {
  const SsmlValidationOptions({
    this.validateAttributes = false,
    this.validateAttributeValues = false,
    this.allowUnknownElements = false,
    this.maxDepth,
  });

  final bool validateAttributes;
  final bool validateAttributeValues;
  final bool allowUnknownElements;
  final int? maxDepth;
}

class SsmlValidationIssue {
  SsmlValidationIssue({
    required this.code,
    required this.message,
    this.elementName,
  });

  final String code;
  final String message;
  final String? elementName;
}

class SsmlValidationResult {
  SsmlValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
  });

  final bool isValid;
  final List<SsmlValidationIssue> errors;
  final List<SsmlValidationIssue> warnings;
}

class SsmlValidator {
  SsmlValidator._();

  static SsmlValidationResult validate(
    String ssml,
    Map<String, List<String>> allowedElements, {
    bool validateAttributes = false,
    bool validateAttributeValues = false,
    bool allowUnknownElements = false,
    int? maxDepth,
  }) {
    final options = SsmlValidationOptions(
      validateAttributes: validateAttributes,
      validateAttributeValues: validateAttributeValues,
      allowUnknownElements: allowUnknownElements,
      maxDepth: maxDepth,
    );

    final errors = <SsmlValidationIssue>[];
    final warnings = <SsmlValidationIssue>[];

    if (ssml.trim().isEmpty) {
      errors.add(SsmlValidationIssue(
        code: 'EMPTY_CONTENT',
        message: 'SSML content is empty or whitespace only',
      ));
      return SsmlValidationResult(
        isValid: false,
        errors: errors,
        warnings: warnings,
      );
    }

    XmlDocument document;
    try {
      document = XmlDocument.parse(ssml);
    } on Object {
      errors.add(SsmlValidationIssue(
        code: 'INVALID_XML',
        message: 'SSML is not a well-formed XML document',
      ));
      return SsmlValidationResult(
        isValid: false,
        errors: errors,
        warnings: warnings,
      );
    }

    final calculatedDepth = _calculateMaxDepth(document.rootElement);
    if (options.maxDepth != null && calculatedDepth > options.maxDepth!) {
      errors.add(SsmlValidationIssue(
        code: 'NESTING_TOO_DEEP',
        message:
            'SSML nesting depth ($calculatedDepth) exceeds maximum allowed (${options.maxDepth})',
      ));
    }

    final allElements = document.findAllElements('*');
    for (final element in allElements) {
      final name = element.name.local;
      if (!allowedElements.containsKey(name)) {
        final issue = SsmlValidationIssue(
          code: 'UNSUPPORTED_ELEMENT',
          message: 'Element is not supported by this provider',
          elementName: name,
        );
        if (options.allowUnknownElements) {
          warnings.add(issue);
        } else {
          errors.add(issue);
        }
        continue;
      }

      if (options.validateAttributes) {
        final allowedAttrs = allowedElements[name] ?? const <String>[];
        for (final attr in element.attributes) {
          final attrName = attr.name.toString();
          if (!allowedAttrs.contains(attrName) &&
              !allowedAttrs.contains(attr.name.local)) {
            errors.add(SsmlValidationIssue(
              code: 'UNSUPPORTED_ATTRIBUTE',
              message: 'Attribute is not supported for this element',
              elementName: '$name.$attrName',
            ));
            continue;
          }

          if (options.validateAttributeValues &&
              !_isValidAttributeValue(attr.name.local, attr.value)) {
            errors.add(SsmlValidationIssue(
              code: 'INVALID_ATTRIBUTE_VALUE',
              message: 'Attribute value is not valid for this attribute',
              elementName: '$name.$attrName',
            ));
          }
        }
      }
    }

    return SsmlValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  static bool isWellFormedXml(String xml) {
    try {
      XmlDocument.parse(xml);
      return true;
    } on Object {
      return false;
    }
  }

  static int _calculateMaxDepth(XmlElement element, [int depth = 1]) {
    var maxDepth = depth;
    for (final child in element.children.whereType<XmlElement>()) {
      final childDepth = _calculateMaxDepth(child, depth + 1);
      if (childDepth > maxDepth) {
        maxDepth = childDepth;
      }
    }
    return maxDepth;
  }

  static bool _isValidAttributeValue(String attributeName, String value) {
    switch (attributeName) {
      case 'time':
        return RegExp(r'^\d+(\.\d+)?(s|ms)$').hasMatch(value);
      case 'strength':
        return const [
          'none',
          'x-weak',
          'weak',
          'medium',
          'strong',
          'x-strong'
        ].contains(value);
      case 'level':
        return const ['strong', 'moderate', 'reduced'].contains(value);
      case 'src':
        return Uri.tryParse(value)?.hasAbsolutePath == true;
      default:
        return true;
    }
  }
}
