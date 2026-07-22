// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$logStoreHash() => r'1241788ea1170fa950296f186126f39e512b2950';

/// The signed-in user's notes (today and historical), newest first, backed by
/// the server. Loads once per session; mutations optimistically update local
/// state after the backend confirms.
///
/// Copied from [LogStore].
@ProviderFor(LogStore)
final logStoreProvider =
    AsyncNotifierProvider<LogStore, List<LogEntry>>.internal(
  LogStore.new,
  name: r'logStoreProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$logStoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LogStore = AsyncNotifier<List<LogEntry>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
