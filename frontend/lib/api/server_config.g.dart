// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_config.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$serverHostStorageHash() => r'11cf960c0cc08e13df49b916e9e61f0e0dc5bbf3';

/// See also [serverHostStorage].
@ProviderFor(serverHostStorage)
final serverHostStorageProvider = Provider<ServerHostStorage>.internal(
  serverHostStorage,
  name: r'serverHostStorageProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$serverHostStorageHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ServerHostStorageRef = ProviderRef<ServerHostStorage>;
String _$apiBaseUrlHash() => r'b529e15b61adbe758c173373ce67ef2fbeb6da62';

/// Every domain except /health is mounted under /api/v1 in server.go
/// (`api := r.Group("/api/v1")`); the generated clients only know their own
/// relative paths (e.g. `/auth/login`, `/voice/transcribe`), so the prefix
/// lives here rather than in each spec.
///
/// Copied from [apiBaseUrl].
@ProviderFor(apiBaseUrl)
final apiBaseUrlProvider = AutoDisposeProvider<String>.internal(
  apiBaseUrl,
  name: r'apiBaseUrlProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$apiBaseUrlHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ApiBaseUrlRef = AutoDisposeProviderRef<String>;
String _$serverHostHash() => r'56c84d47f923baab89a49ba8d9d196e433d24707';

/// The backend host the app currently talks to. Editable from the login
/// screen, like any self-hosted client (Mastodon, Matrix, etc. all ask "which
/// server?" before signing in) — this is a LAN app with no fixed home server.
/// Seeded from the persisted choice in main() before the widget tree builds;
/// defaults to [defaultApiHost] otherwise.
///
/// Copied from [ServerHost].
@ProviderFor(ServerHost)
final serverHostProvider = NotifierProvider<ServerHost, String>.internal(
  ServerHost.new,
  name: r'serverHostProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$serverHostHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ServerHost = Notifier<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
