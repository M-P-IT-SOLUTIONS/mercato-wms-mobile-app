import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the data comes from.
enum SessionMode {
  /// Real Open Mercato with the `mobile_sync` module.
  om,

  /// In-app fake server with demo data (no network needed).
  demo,
}

/// Persisted login state. Tokens never go to SQLite.
class Session {
  const Session({
    required this.mode,
    this.baseUrl,
    this.email,
    this.accessToken,
    this.refreshToken,
    this.identity,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    mode: SessionMode.values.byName(json['mode'] as String? ?? 'om'),
    baseUrl: json['baseUrl'] as String?,
    email: json['email'] as String?,
    accessToken: json['accessToken'] as String?,
    refreshToken: json['refreshToken'] as String?,
    identity: json['identity'] as String?,
  );

  final SessionMode mode;
  final String? baseUrl;
  final String? email;
  final String? accessToken;
  final String? refreshToken;

  /// Who the local database belongs to (`baseUrl|userId`). When it changes,
  /// the local data is wiped, so data of two accounts is never mixed.
  final String? identity;

  Session copyWith({
    String? accessToken,
    String? refreshToken,
    String? identity,
  }) => Session(
    mode: mode,
    baseUrl: baseUrl,
    email: email,
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    identity: identity ?? this.identity,
  );

  Map<String, dynamic> toJson() => {
    'mode': mode.name,
    'baseUrl': baseUrl,
    'email': email,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'identity': identity,
  };
}

abstract class SessionStore {
  Future<Session?> read();
  Future<void> write(Session? session);

  /// Identity the local database was last filled for (survives logout).
  Future<String?> readDataIdentity();
  Future<void> writeDataIdentity(String? identity);
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'wms_session';
  static const _identityKey = 'wms_data_identity';

  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Session.fromJson((jsonDecode(raw) as Map).cast<String, dynamic>());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(Session? session) => session == null
      ? _storage.delete(key: _sessionKey)
      : _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));

  @override
  Future<String?> readDataIdentity() => _storage.read(key: _identityKey);

  @override
  Future<void> writeDataIdentity(String? identity) => identity == null
      ? _storage.delete(key: _identityKey)
      : _storage.write(key: _identityKey, value: identity);
}

class InMemorySessionStore implements SessionStore {
  Session? _session;
  String? _identity;

  @override
  Future<Session?> read() async => _session;

  @override
  Future<void> write(Session? session) async => _session = session;

  @override
  Future<String?> readDataIdentity() async => _identity;

  @override
  Future<void> writeDataIdentity(String? identity) async =>
      _identity = identity;
}
