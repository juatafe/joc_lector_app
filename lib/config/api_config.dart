class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'JOC_API_BASE_URL',
    defaultValue: 'https://provestalens.es',
  );

  static bool get teBackendConfigurat => baseUrl.trim().isNotEmpty;
}
