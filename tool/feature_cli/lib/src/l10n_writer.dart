import 'dart:convert';

import 'api_config.dart';
import 'menu_config.dart';

class L10nWriter {
  static Map<String, String> buildTemplateVariables({
    required String name,
    required FeatureMenuConfig? menuConfig,
    required FeatureApiConfig? apiConfig,
  }) {
    final vars = <String, String>{};

    if (menuConfig != null) {
      vars['menu_imports'] = '''
import 'package:{{name}}/src/l10n/{{name}}_l10n_extension.dart';
import 'package:solar_iconkit/solar_iconkit.dart';
''';
      vars['menu_entry'] =
          '''

  @override
  FeatureMenuEntry? get menuEntry => FeatureMenuEntry(
        id: '{{name}}',
        routePath: {{Name}}Routes.root,
        icon: SolarIcons.${menuConfig.icon},
        color: const Color(0xFF${menuConfig.color}),
        order: ${menuConfig.order},
        access: MenuAccess.${menuConfig.access},
        titleBuilder: (context) => context.{{name}}L10n.{{name}}MenuTitle,
        subtitleBuilder: (context) => context.{{name}}L10n.{{name}}MenuSubtitle,
        descriptionBuilder: (context) => context.{{name}}L10n.{{name}}MenuDescription,
      );
''';
      if (menuConfig.access == 'permission') {
        vars['demo_permissions'] = '''

  @override
  List<DemoModulePermission> get permissions => const [
        DemoModulePermission(code: '{{name}}'),
      ];
''';
      } else {
        vars['demo_permissions'] = '';
      }
      vars['menu_arb'] =
          ''',
  "{{name}}MenuTitle": ${jsonEncode(menuConfig.title)},
  "{{name}}MenuSubtitle": ${jsonEncode(menuConfig.subtitle)},
  "{{name}}MenuDescription": ${jsonEncode(menuConfig.description)}''';

      vars['menu_arb_en'] =
          ''',
  "{{name}}MenuTitle": ${jsonEncode(menuConfig.title)},
  "@{{name}}MenuTitle": {
    "description": "Menu title for {{Name}}"
  },
  "{{name}}MenuSubtitle": ${jsonEncode(menuConfig.subtitle)},
  "@{{name}}MenuSubtitle": {
    "description": "Menu subtitle for {{Name}}"
  },
  "{{name}}MenuDescription": ${jsonEncode(menuConfig.description)},
  "@{{name}}MenuDescription": {
    "description": "Menu description for {{Name}}"
  }''';
    } else {
      vars['menu_imports'] = '';
      vars['menu_entry'] = '';
      vars['demo_permissions'] = '';
      vars['menu_arb'] = '';
      vars['menu_arb_en'] = '';
    }

    if (apiConfig != null) {
      vars['api_service_import'] = "import 'package:{{name}}/src/config/{{name}}_api.dart';\n";
      vars['api_service_entry'] = '''

  @override
  List<ApiServiceSpec> get apiServices => const [{{name}}Api];
''';
      vars['api_client_injection'] = "@Named('{{name}}') ";
      vars['api_base_urls'] = apiConfig.renderBaseUrls();
      vars['api_auth_spec'] = apiConfig.renderAuthSpec(name);
    } else {
      vars['api_service_import'] = '';
      vars['api_service_entry'] = '';
      vars['api_client_injection'] = '';
      vars['api_base_urls'] = '{}';
      vars['api_auth_spec'] = 'ApiAuthSpec.none()';
    }

    return vars;
  }
}
