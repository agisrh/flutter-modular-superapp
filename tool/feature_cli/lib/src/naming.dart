class FeatureNaming {
  static final RegExp _validNameRegex = RegExp(r'^[a-z][a-z0-9_]*$');

  static bool isValidName(String name) => _validNameRegex.hasMatch(name);

  static void validate(String name) {
    if (!isValidName(name)) {
      throw ArgumentError(
        'Invalid feature name "$name". Feature names must match ^[a-z][a-z0-9_]*\$.',
      );
    }
  }

  static String toPascalCase(String name) {
    return name
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join();
  }
}
