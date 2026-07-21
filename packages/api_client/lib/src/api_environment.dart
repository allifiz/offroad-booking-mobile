enum ApiEnvironment { development, staging, production }

class ApiConfig {
  const ApiConfig({required this.environment, required this.baseUrl});

  factory ApiConfig.fromDartDefines() {
    const environmentName = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000/api/v1',
    );

    return ApiConfig(
      environment: ApiEnvironment.values.firstWhere(
        (value) => value.name == environmentName,
        orElse: () => ApiEnvironment.development,
      ),
      baseUrl: baseUrl,
    );
  }

  final ApiEnvironment environment;
  final String baseUrl;
}
