// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medication_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$medicationRepositoryHash() =>
    r'5d92ec12cfbf59f713b4e67143d6d2d244ec78b8';

/// See also [medicationRepository].
@ProviderFor(medicationRepository)
final medicationRepositoryProvider =
    AutoDisposeProvider<MedicationRepository>.internal(
  medicationRepository,
  name: r'medicationRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$medicationRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MedicationRepositoryRef = AutoDisposeProviderRef<MedicationRepository>;
String _$medicationNotifierHash() =>
    r'7558d94f74d7eb7c4fbbbb7ff722fde176bfe14b';

/// See also [MedicationNotifier].
@ProviderFor(MedicationNotifier)
final medicationNotifierProvider = AutoDisposeAsyncNotifierProvider<
    MedicationNotifier, List<Medication>>.internal(
  MedicationNotifier.new,
  name: r'medicationNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$medicationNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MedicationNotifier = AutoDisposeAsyncNotifier<List<Medication>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
