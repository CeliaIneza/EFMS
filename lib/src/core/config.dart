class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'EFMS_BASE_URL',
    defaultValue: 'http://41.186.37.36:8081/api',
  );
}

  