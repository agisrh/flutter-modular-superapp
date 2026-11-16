class FeatureMenuConfig {
  const FeatureMenuConfig({
    required this.title,
    this.subtitle = '',
    this.description = '',
    this.icon = 'widget2',
    this.color = '2563EB',
    this.access = 'permission',
    required this.order,
  });

  final String title;
  final String subtitle;
  final String description;
  final String icon;
  final String color;
  final String access; // 'public' or 'permission'
  final int order;
}

class MenuColorValidator {
  static String normalize(String input) {
    final clean = input.startsWith('#') ? input.substring(1) : input;
    final regex = RegExp(r'^[0-9a-fA-F]{6}$');
    if (!regex.hasMatch(clean)) {
      throw ArgumentError(
        'Invalid color hex "$input". Must be a 6-digit hex code (e.g. 2563EB or #2563EB).',
      );
    }
    return clean.toUpperCase();
  }
}

class MenuAccessValidator {
  static String validate(String input) {
    final lower = input.trim().toLowerCase();
    if (lower != 'public' && lower != 'permission') {
      throw ArgumentError(
        'Invalid access "$input". Must be either "public" or "permission".',
      );
    }
    return lower;
  }
}
