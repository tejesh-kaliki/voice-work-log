// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$logStoreHash() => r'3d7a3f80bee962511b81c135e5ff8163625314ad';

/// In-memory list of this session's captured notes, newest first.
///
/// Persistence to the backend is a later step; for now entries live only while
/// the app is running.
///
/// Copied from [LogStore].
@ProviderFor(LogStore)
final logStoreProvider = NotifierProvider<LogStore, List<LogEntry>>.internal(
  LogStore.new,
  name: r'logStoreProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$logStoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LogStore = Notifier<List<LogEntry>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
