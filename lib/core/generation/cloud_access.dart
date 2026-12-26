import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Worker address given to an Android or iPhone build with
/// `--dart-define=CLOUD_URL=https://...`; the web edition never reads it.
const cloudUrl = String.fromEnvironment('CLOUD_URL');

/// The origin inside [value], or null when a phone must not call it.
///
/// Only https is accepted, because every request carries the family password.
Uri? parseCloudAddress(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      !uri.isScheme('https') ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return Uri.parse(uri.origin);
}

/// The `Authorization` value the Worker compares, or null when [password]
/// can never be right.
///
/// The Worker builds its side with `btoa`, which writes one Latin-1 byte per
/// character and refuses everything above U+00FF, so UTF-8 would not match.
String? cloudAuthorization(String password) {
  if (password.isEmpty || password.codeUnits.any((unit) => unit > 0xFF)) {
    return null;
  }
  return 'Basic ${base64Encode(latin1.encode('family:$password'))}';
}

/// How an app outside the browser shows the Worker it belongs to the family.
class CloudLogin {
  /// Creates the login a phone build's generator uses.
  const CloudLogin({required this.password, required this.onRefused});

  /// Reads the saved family password, null while none is saved.
  final Future<String?> Function() password;

  /// Reports that the Worker no longer accepts the saved password.
  final void Function() onRefused;
}

/// Sends [request] with what a browser would add for the family's own site.
///
/// Redirects are not followed, so the password never reaches another host.
Future<http.Response> sendWithCloudLogin(
  http.Client client,
  http.Request request,
  String authorization,
) async {
  request
    ..followRedirects = false
    ..headers['Authorization'] = authorization
    ..headers['Origin'] = request.url.origin;
  return http.Response.fromStream(await client.send(request));
}

/// What the Worker said about one typed password.
enum CloudPasswordCheck {
  /// It opened the family's site.
  accepted,

  /// The Worker does not know it.
  refused,

  /// No usable answer came back, so nothing is known about the password.
  unreachable,
}

/// Tries [password] on a static file, which uses no AI allowance.
Future<CloudPasswordCheck> checkCloudPassword(
  http.Client client,
  Uri address,
  String password,
) async {
  final authorization = cloudAuthorization(password);
  if (authorization == null) return CloudPasswordCheck.refused;
  try {
    final response = await sendWithCloudLogin(
      client,
      http.Request('GET', address.resolve('/version.json')),
      authorization,
    ).timeout(const Duration(seconds: 20));
    return switch (response.statusCode) {
      200 => CloudPasswordCheck.accepted,
      401 => CloudPasswordCheck.refused,
      _ => CloudPasswordCheck.unreachable,
    };
  } on Exception {
    return CloudPasswordCheck.unreachable;
  }
}
