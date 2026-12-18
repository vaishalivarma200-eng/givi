String? readStoredSessionToken() => null;

void saveStoredSessionToken(String? token) {}

String? readMetaGoogleClientId() => null;

Future<String> requestGoogleAccessToken(String clientId) async {
  throw UnsupportedError('Google Web OAuth popup is only available in browser sessions.');
}

