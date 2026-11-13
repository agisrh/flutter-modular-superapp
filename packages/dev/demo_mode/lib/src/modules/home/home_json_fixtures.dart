/// In-memory JSON fixture payloads for the Home/Modules mock routes.
///
/// Kept in sync with `fixtures/json/home/*.json`.
const Map<String, String> homeJsonFixtures = <String, String>{
  'home/modules_200_empty.json': r'''
{
  "items": []
}
''',
  'home/modules_500_error.json': r'''
{}
''',
};
