class AppConfig {
  AppConfig._();

  static const appName = 'Khati Rishtey';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );
  static const connectTimeout = Duration(seconds: 30);
  static const receiveTimeout = Duration(seconds: 30);
  static const useStaticData = bool.fromEnvironment(
    'USE_STATIC_DATA',
    defaultValue: true,
  );
}
