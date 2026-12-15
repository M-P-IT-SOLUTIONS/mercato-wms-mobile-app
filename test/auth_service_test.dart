import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wms_mobile/app/auth_service.dart';
import 'package:wms_mobile/app/session_store.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

String _jwt(Map<String, Object?> claims) {
  String enc(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${enc({'alg': 'none'})}.${enc(claims)}.sig';
}

void main() {
  late InMemorySessionStore store;
  late _Adapter adapter;
  late AuthService auth;
  var now = DateTime.utc(2026, 12, 9, 12);

  AuthService build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final dio = Dio(BaseOptions(validateStatus: (_) => true))
      ..httpClientAdapter = adapter;
    return AuthService(store, dio: dio, now: () => now);
  }

  setUp(() {
    store = InMemorySessionStore();
    now = DateTime.utc(2026, 12, 9, 12);
  });

  test(
    'login stores tokens, normalizes the URL and reads the user id',
    () async {
      final token = _jwt({
        'sub': 'user-1',
        'exp': now.add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
      });
      auth = build(
        (o) => _json(200, {'ok': true, 'token': token, 'refreshToken': 'r1'}),
      );
      await auth.login(
        baseUrl: 'localhost:3000/',
        email: ' a@b.pl ',
        password: 'x',
      );
      expect(
        adapter.requests.single.uri.toString(),
        'http://localhost:3000/api/auth/login',
      );
      expect(
        adapter.requests.single.contentType,
        contains('x-www-form-urlencoded'),
      );
      expect(auth.userId, 'user-1');
      expect(auth.session!.identity, 'http://localhost:3000|user-1');
      expect((await store.read())!.refreshToken, 'r1');
    },
  );

  test('wrong credentials give a Polish message', () async {
    auth = build(
      (o) => _json(401, {'ok': false, 'error': 'Invalid credentials'}),
    );
    expect(
      () => auth.login(baseUrl: 'http://x', email: 'a@b.pl', password: 'bad'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('Nieprawidłowy'),
        ),
      ),
    );
    expect(auth.isLoggedIn, isFalse);
  });

  test('expired token is refreshed before use', () async {
    final old = _jwt({
      'sub': 'u',
      'exp':
          now.subtract(const Duration(minutes: 1)).millisecondsSinceEpoch ~/
          1000,
    });
    final fresh = _jwt({
      'sub': 'u',
      'exp': now.add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
    });
    auth = build((o) {
      if (o.path.endsWith('/api/auth/login')) {
        return _json(200, {'token': old, 'refreshToken': 'r'});
      }
      return _json(200, {'ok': true, 'accessToken': fresh});
    });
    await auth.login(baseUrl: 'http://x', email: 'a@b.pl', password: 'p');
    expect(await auth.accessToken(), fresh);
    final refresh = adapter.requests.last;
    expect(refresh.path, endsWith('/api/auth/session/refresh'));
    expect(refresh.data, {'refreshToken': 'r'});
  });

  test('concurrent refreshes share one request', () async {
    final old = _jwt({'sub': 'u', 'exp': 1});
    auth = build((o) {
      if (o.path.endsWith('/api/auth/login')) {
        return _json(200, {'token': old, 'refreshToken': 'r'});
      }
      return _json(200, {
        'accessToken': _jwt({'sub': 'u', 'exp': 9999999999}),
      });
    });
    await auth.login(baseUrl: 'http://x', email: 'a@b.pl', password: 'p');
    await Future.wait([auth.refresh(), auth.refresh(), auth.refresh()]);
    expect(
      adapter.requests.where((r) => r.path.endsWith('/refresh')),
      hasLength(1),
    );
  });

  test(
    'a rejected refresh token requires a new login but keeps the session',
    () async {
      final old = _jwt({'sub': 'u', 'exp': 1});
      auth = build((o) {
        if (o.path.endsWith('/api/auth/login')) {
          return _json(200, {'token': old, 'refreshToken': 'r'});
        }
        return _json(401, {'ok': false});
      });
      await auth.login(baseUrl: 'http://x', email: 'a@b.pl', password: 'p');
      expect(await auth.refresh(), isFalse);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.needsLogin, isTrue);
      expect(
        auth.session!.identity,
        'http://x|u',
      ); // local data stays attributable
    },
  );

  test('demo session needs no token', () async {
    auth = build((o) => _json(500, {}));
    await auth.startDemo();
    expect(auth.isDemo, isTrue);
    expect(await auth.accessToken(), isNull);
    expect(auth.needsLogin, isFalse);
  });
}
