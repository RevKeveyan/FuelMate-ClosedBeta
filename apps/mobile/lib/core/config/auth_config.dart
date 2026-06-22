class AuthConfig {
  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static bool get googleSignInEnabled => googleClientId.isNotEmpty;
}
