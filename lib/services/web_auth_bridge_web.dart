import 'dart:js_interop';
import 'package:web/web.dart' as web;

@JS('veyraRequestGoogleAccessToken')
external JSPromise<JSString> _jsRequestGoogleAccessToken(JSString clientId);

const String _tokenStorageKey = 'veyra_session_token';

String? readStoredSessionToken() {
  try {
    final val = web.window.localStorage.getItem(_tokenStorageKey);
    return (val != null && val.isNotEmpty) ? val : null;
  } catch (_) {
    return null;
  }
}

void saveStoredSessionToken(String? token) {
  try {
    if (token == null || token.isEmpty) {
      web.window.localStorage.removeItem(_tokenStorageKey);
    } else {
      web.window.localStorage.setItem(_tokenStorageKey, token);
    }
  } catch (_) {}
}

String? readMetaGoogleClientId() {
  try {
    final meta = web.document.querySelector('meta[name="google-signin-client_id"]');
    final content = meta?.getAttribute('content')?.trim();
    if (content != null &&
        content.isNotEmpty &&
        !content.startsWith('YOUR_WEB_CLIENT_ID')) {
      return content;
    }
  } catch (_) {}
  return null;
}

Future<String> requestGoogleAccessToken(String clientId) async {
  final jsStr = await _jsRequestGoogleAccessToken(clientId.toJS).toDart;
  return jsStr.toDart;
}

