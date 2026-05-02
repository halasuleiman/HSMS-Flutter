class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://hscs.runasp.net/';
  static const Duration requestTimeout = Duration(seconds: 20);
}

class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/api/Auth/login';
  static const String registerAuthorizedMember = '/api/Auth/register-authorized-member';
}
