// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recorder_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

<<<<<<< HEAD:frontend/lib/auth/auth_controller.g.dart
String _$pendingVerificationControllerHash() =>
    r'5d93ad956d3affa4d8c85fa0ad264b81add993a4';

/// Holds the pending verification between the signup and OTP screens. Null when
/// nothing is awaiting verification.
///
/// Copied from [PendingVerificationController].
@ProviderFor(PendingVerificationController)
final pendingVerificationControllerProvider = NotifierProvider<
    PendingVerificationController, PendingVerification?>.internal(
  PendingVerificationController.new,
  name: r'pendingVerificationControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pendingVerificationControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PendingVerificationController = Notifier<PendingVerification?>;
String _$authControllerHash() => r'ecc3924c2e90f908fd2422d611c7290a82808fd6';
=======
String _$recorderControllerHash() =>
    r'65e6bdc64a8a88b3d6c1d6f809e3eee57c9782fd';
>>>>>>> 2901963 (Add basic voice setup with frontend integrated):frontend/lib/voice/recorder_controller.g.dart

/// See also [RecorderController].
@ProviderFor(RecorderController)
final recorderControllerProvider =
    AutoDisposeNotifierProvider<RecorderController, RecorderState>.internal(
  RecorderController.new,
  name: r'recorderControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recorderControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RecorderController = AutoDisposeNotifier<RecorderState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
