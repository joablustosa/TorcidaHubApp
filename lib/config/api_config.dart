class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://festaproapi-b3gtbuaegjbucyap.canadacentral-01.azurewebsites.net',
  );

  static const String localBaseUrl = 'http://localhost:53268';
}
