import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:miko_hero/core/generation/cloud_access.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';

import '../../support/fake_bridge_http_client.dart';
import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// How a request signs in: by itself in an Android or iPhone app, never in a
/// browser.
void main() {
  group('the address', () {
    test('keeps only an https origin', () {
      expect(
        parseCloudAddress(' https://books.example/path?x=1 '),
        Uri.parse('https://books.example'),
      );
      for (final refused in <String>[
        '',
        'http://books.example',
        'books.example',
        'https://',
        'https://user:secret@books.example',
      ]) {
        expect(parseCloudAddress(refused), isNull, reason: refused);
      }
    });
  });

  group('the header', () {
    test('has the bytes of btoa, which are Latin-1 and not UTF-8', () {
      // node -e 'console.log(btoa("family:pässword"))'
      expect(cloudAuthorization('pässword'), 'Basic ZmFtaWx5OnDkc3N3b3Jk');
    });

    test('is not made for a password btoa could never hold', () {
      expect(cloudAuthorization('كلمة'), isNull);
      expect(cloudAuthorization(''), isNull);
    });
  });

  group('a story request', () {
    test('from a browser carries no login of its own', () async {
      final client = _answering(200);
      expect(await _rewrite(client), 'New words.');

      final headers = _lowerCased(client.requests.single);
      expect(headers, isNot(contains('authorization')));
      expect(headers, isNot(contains('origin')));
      expect(headers['x-hero-consent'], 'portrait-v1');
      expect(client.requests.single.followRedirects, isTrue);
    });

    test('from an app signs in and names the origin', () async {
      final client = _answering(200);
      final login = _Login('made-up-password');
      expect(await _rewrite(client, login: login), 'New words.');

      final request = client.requests.single;
      final headers = _lowerCased(request);
      expect('${request.url}', 'https://books.example/api/rewrite');
      expect(
        headers['authorization'],
        'Basic ${base64Encode(ascii.encode('family:made-up-password'))}',
      );
      expect(headers['origin'], 'https://books.example');
      expect(headers['x-hero-consent'], 'portrait-v1');
      expect(headers['content-type'], startsWith('application/json'));
      expect(request.followRedirects, isFalse);
      expect(request.contentLength, request.bodyBytes.length);
      expect(client.jsonBodiesFor('/api/rewrite').single['page'], 'صفحة é');
      expect(login.refusals, 0);
    });

    test('refused with 401 says so once and is not repeated', () async {
      final client = _answering(401);
      final login = _Login('old-password');

      await expectLater(
        _rewrite(client, login: login),
        throwsA(CloudFailure.signedOut),
      );
      expect(client.requests, hasLength(1));
      expect(login.refusals, 1);
    });

    test('refused with 401 in a browser fails as it always did', () async {
      await expectLater(
        _rewrite(_answering(401)),
        throwsA(CloudFailure.unavailable),
      );
    });

    test('without a saved password never leaves the phone', () async {
      final client = _answering(200);
      await expectLater(
        _rewrite(client, login: _Login(null)),
        throwsA(CloudFailure.signedOut),
      );
      expect(client.requests, isEmpty);
    });

    test('without an address says the build cannot make stories', () async {
      final client = _answering(200);
      await expectLater(
        _rewrite(client, login: _Login('made-up-password'), origin: Uri()),
        throwsA(CloudFailure.noAddress),
      );
      expect(client.requests, isEmpty);
    });

    test('does not take the password along a redirect', () async {
      // Real sockets: whether a redirect is followed is up to the client.
      final asked = <String>[];
      final elsewhere = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      elsewhere.listen((request) {
        asked.add('elsewhere');
        request.response.close();
      });
      final family = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      family.listen((request) {
        asked.add(request.headers.value('authorization') ?? '');
        request.response
          ..statusCode = HttpStatus.temporaryRedirect
          ..headers.set('location', 'http://127.0.0.1:${elsewhere.port}/')
          ..close();
      });
      final client = IOClient();
      addTearDown(() async {
        client.close();
        await family.close(force: true);
        await elsewhere.close(force: true);
      });

      final answer = await checkCloudPassword(
        client,
        Uri.parse('http://127.0.0.1:${family.port}'),
        'made-up-password',
      );

      expect(answer, CloudPasswordCheck.unreachable);
      expect(asked, <String>[cloudAuthorization('made-up-password')!]);
    });
  });

  group('checking a password', () {
    test('asks for a static file, which costs no AI allowance', () async {
      final client = _answering(200);
      expect(await _check(client), CloudPasswordCheck.accepted);
      expect(client.requests.single.method, 'GET');
      expect(
        '${client.requests.single.url}',
        'https://books.example/version.json',
      );
    });

    test('tells a wrong password from a server that cannot answer', () async {
      expect(await _check(_answering(401)), CloudPasswordCheck.refused);
      expect(await _check(_answering(302)), CloudPasswordCheck.unreachable);
      expect(await _check(_answering(500)), CloudPasswordCheck.unreachable);
      expect(
        await _check(
          FakeBridgeHttpClient((_) async => throw http.ClientException('off')),
        ),
        CloudPasswordCheck.unreachable,
      );
    });
  });
}

class _Login {
  _Login(this.password);

  final String? password;
  int refusals = 0;
}

FakeBridgeHttpClient _answering(int status) {
  return FakeBridgeHttpClient(
    (_) async => bridgeJsonResponse(<String, Object>{
      'text': 'New words.',
    }, statusCode: status),
  );
}

Future<CloudPasswordCheck> _check(http.Client client) {
  return checkCloudPassword(
    client,
    Uri.parse('https://books.example'),
    'made-up-password',
  );
}

/// Asks for one page again: the smallest real request the generator makes.
Future<String> _rewrite(http.Client client, {_Login? login, Uri? origin}) {
  final story = book(profileId: 'miko');
  return CloudStoryGenerator(
    client: client,
    store: InMemoryIllustrationStore(),
    profileFor: (_) => child(),
    origin: origin ?? Uri.parse('https://books.example'),
    onPicture: (_, _) {},
    retryDelay: Duration.zero,
    login: login == null
        ? null
        : CloudLogin(
            password: () async => login.password,
            onRefused: () => login.refusals++,
          ),
  ).rewritePage(
    story.content.request,
    pages: <String>['صفحة é', 'The end.'],
    index: 0,
    kind: CloudRewriteKind.shorter,
  );
}

Map<String, String> _lowerCased(http.Request request) {
  return <String, String>{
    for (final header in request.headers.entries)
      header.key.toLowerCase(): header.value,
  };
}
