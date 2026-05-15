import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../models/medication.dart';
import '../data/medication_repository.dart';

part 'medication_provider.g.dart';

@riverpod
MedicationRepository medicationRepository(MedicationRepositoryRef ref) {
  return MedicationRepository();
}

@riverpod
class MedicationNotifier extends _$MedicationNotifier {
  @override
Future<List<Medication>> build() async {
  final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
  if (userId.isEmpty) return [];
  return ref.read(medicationRepositoryProvider).getMedications(userId);
}

  Future<void> addMedication(Medication medication) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(medicationRepositoryProvider).addMedication(medication);
      final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
      return ref.read(medicationRepositoryProvider).getMedications(userId);
    });
  }

  Future<void> deleteMedication(String medicationId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(medicationRepositoryProvider)
          .deleteMedication(medicationId, userId);
      return ref.read(medicationRepositoryProvider).getMedications(userId);
    });
  }
}