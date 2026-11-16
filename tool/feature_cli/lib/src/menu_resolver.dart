import 'dart:io';
import 'package:path/path.dart' as p;

import 'icon_validator.dart';
import 'menu_config.dart';
import 'prompter.dart';

class MenuResolver {
  static int findNextDefaultOrder(String repoRoot) {
    var maxOrder = 0;
    final featuresDir = Directory(p.join(repoRoot, 'packages', 'features'));
    if (!featuresDir.existsSync()) return 10;

    final orderPattern = RegExp(r'order:\s*(\d+)');
    for (final dir in featuresDir.listSync().whereType<Directory>()) {
      final moduleFile = File(p.join(
          dir.path, 'lib', 'src', '${p.basename(dir.path)}_module.dart'));
      if (moduleFile.existsSync()) {
        final content = moduleFile.readAsStringSync();
        for (final match in orderPattern.allMatches(content)) {
          final val = int.tryParse(match.group(1)!);
          if (val != null && val > maxOrder) {
            maxOrder = val;
          }
        }
      }
    }
    return maxOrder == 0 ? 10 : maxOrder + 10;
  }

  static void validateMenuIdUnique(String repoRoot, String featureName) {
    final featuresDir = Directory(p.join(repoRoot, 'packages', 'features'));
    if (!featuresDir.existsSync()) return;

    final idPattern = RegExp(r'''id:\s*['"]([^'"]+)['"]''');
    for (final dir in featuresDir.listSync().whereType<Directory>()) {
      final modName = p.basename(dir.path);
      if (modName == featureName) continue;
      final libDir = Directory(p.join(dir.path, 'lib'));
      if (!libDir.existsSync()) continue;

      for (final entity in libDir.listSync(recursive: true).whereType<File>()) {
        if (entity.path.endsWith('.dart')) {
          final content = entity.readAsStringSync();
          if (content.contains('FeatureMenuEntry')) {
            final match = idPattern.firstMatch(content);
            if (match != null && match.group(1) == featureName) {
              throw ArgumentError(
                'Menu ID "$featureName" is already used by module "$modName".',
              );
            }
          }
        }
      }
    }
  }

  /// Validates menu flags before interactive prompt starts.
  static void validateMenuFlags({
    required String repoRoot,
    String? color,
    String? access,
    String? icon,
    IconLookup? iconLookup,
  }) {
    if (color != null) {
      MenuColorValidator.normalize(color);
    }
    if (access != null) {
      MenuAccessValidator.validate(access);
    }
    if (icon != null) {
      SolarIconValidator.validate(
        icon,
        repoRoot: repoRoot,
        iconLookup: iconLookup,
      );
    }
  }

  static FeatureMenuConfig? resolve({
    required String repoRoot,
    required String name,
    required bool noMenu,
    String? title,
    String? subtitle,
    String? description,
    String? icon,
    String? color,
    String? access,
    int? order,
    required Prompter prompter,
    IconLookup? iconLookup,
  }) {
    if (noMenu) return null;

    validateMenuIdUnique(repoRoot, name);

    final hasAnyMenuFlag = title != null ||
        subtitle != null ||
        description != null ||
        icon != null ||
        color != null ||
        access != null ||
        order != null;

    final isInteractive = !hasAnyMenuFlag && prompter.hasTerminal;
    final nextOrder = findNextDefaultOrder(repoRoot);

    String resolvedTitle;
    String resolvedSubtitle;
    String resolvedDescription;
    String resolvedIcon;
    String resolvedColor;
    String resolvedAccess;
    int resolvedOrder;

    if (isInteractive) {
      resolvedTitle = prompter.prompt('Menu title', required: true).trim();
      resolvedSubtitle =
          prompter.prompt('Menu subtitle (optional)', required: false).trim();
      resolvedDescription = prompter
          .prompt('Menu description (optional)', required: false)
          .trim();
      resolvedIcon = prompter
          .prompt('Menu icon (SolarIcons)', defaultValue: 'widget2')
          .trim();
      resolvedColor =
          prompter.prompt('Hex color', defaultValue: '2563EB').trim();
      resolvedAccess = prompter
          .prompt('Menu access (public/permission)', defaultValue: 'permission')
          .trim();
      resolvedOrder = int.tryParse(prompter
              .prompt('Menu order', defaultValue: '$nextOrder')
              .trim()) ??
          nextOrder;
    } else {
      if (title == null || title.trim().isEmpty) {
        throw ArgumentError(
          'Missing menu title in non-terminal mode. Provide --title="<title>" or use --no-menu to skip menu.',
        );
      }
      resolvedTitle = title.trim();
      resolvedSubtitle = subtitle?.trim() ?? '';
      resolvedDescription = description?.trim() ?? '';
      resolvedIcon = icon?.trim() ?? 'widget2';
      resolvedColor = color?.trim() ?? '2563EB';
      resolvedAccess = access?.trim() ?? 'permission';
      resolvedOrder = order ?? nextOrder;
    }

    final normalizedColor = MenuColorValidator.normalize(resolvedColor);
    final normalizedAccess = MenuAccessValidator.validate(resolvedAccess);
    SolarIconValidator.validate(
      resolvedIcon,
      repoRoot: repoRoot,
      iconLookup: iconLookup,
    );

    return FeatureMenuConfig(
      title: resolvedTitle,
      subtitle: resolvedSubtitle,
      description: resolvedDescription,
      icon: resolvedIcon,
      color: normalizedColor,
      access: normalizedAccess,
      order: resolvedOrder,
    );
  }
}
