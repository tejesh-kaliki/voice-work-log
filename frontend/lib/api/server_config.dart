import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'server_config.g.dart';

/// Default backend host baked in at build time. Self-hosted users can point
/// the app at their own server from the login screen instead (see
/// widgets/server_dialog.dart) — [ServerHost] is what actually decides the
/// running host; this is only the fallback for a fresh install.
///   flutter run --dart-define=API_BASE_URL=https://voicelog.example.com
const defaultApiHost = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

/// Persists the user-chosen backend host across restarts.
class ServerHostStorage {
  ServerHostStorage(this._storage);
  final FlutterSecureStorage _storage;
  static const _key = 'server_host';

  Future<String?> read() => _storage.read(key: _key);
  Future<void> write(String host) => _storage.write(key: _key, value: host);
}

@Riverpod(keepAlive: true)
ServerHostStorage serverHostStorage(Ref ref) =>
    ServerHostStorage(const FlutterSecureStorage());

/// The backend host the app currently talks to. Editable from the login
/// screen, like any self-hosted client (Mastodon, Matrix, etc. all ask "which
/// server?" before signing in) — this is a LAN app with no fixed home server.
/// Seeded from the persisted choice in main() before the widget tree builds;
/// defaults to [defaultApiHost] otherwise.
@Riverpod(keepAlive: true)
class ServerHost extends _$ServerHost {
  @override
  String build() => defaultApiHost;

  Future<void> setHost(String host) async {
    final trimmed = host.trim();
    if (trimmed.isEmpty || trimmed == state) return;
    state = trimmed;
    await ref.read(serverHostStorageProvider).write(trimmed);
  }
}

/// Every domain except /health is mounted under /api/v1 in server.go
/// (`api := r.Group("/api/v1")`); the generated clients only know their own
/// relative paths (e.g. `/auth/login`, `/voice/transcribe`), so the prefix
/// lives here rather than in each spec.
@riverpod
String apiBaseUrl(Ref ref) => '${ref.watch(serverHostProvider)}/api/v1';
