class AppConfig {
  AppConfig._();

  static const appName = 'Khati Rishtey';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  // Amount is supplied in paise and stays unavailable until configured from
  // an approved fee source.
  static const registrationFeePaise = int.fromEnvironment(
    'REGISTRATION_FEE_PAISE',
    defaultValue: 0,
  );
  // No Aadhaar provider/contract is present in this project yet.
  static const aadhaarVerificationAvailable = false;
  // No approved payment gateway/confirmation contract is present yet.
  static const paymentIntegrationAvailable = false;
  static const connectTimeout = Duration(seconds: 30);
  static const receiveTimeout = Duration(seconds: 30);
  static const useStaticData = bool.fromEnvironment(
    'USE_STATIC_DATA',
    defaultValue: true,
  );

  static bool get useOfflineRepositories =>
      useStaticData || apiBaseUrl.trim().isEmpty;
}
