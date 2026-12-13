abstract final class Env {
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');
  static const String name = String.fromEnvironment(
    'ENV',
    defaultValue: 'local',
  );
}
