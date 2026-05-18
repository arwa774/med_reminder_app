import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/medication.dart';
import '../../../core/local/local_storage_service.dart';

class MedicationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter un médicament
  Future<void> addMedication(Medication medication) async {
    // 1. Sauvegarde locale d'abord
    final localMeds = await LocalStorageService.getMedications();
    localMeds.add(medication);
    await LocalStorageService.saveMedications(localMeds);

    // 2. Sync cloud
    await _firestore
        .collection('users')
        .doc(medication.userId)
        .collection('medications')
        .doc(medication.id)
        .set(medication.toMap());
  }

  // Récupérer les médicaments (offline-first)
  Future<List<Medication>> getMedications(String userId) async {
    // 1. Essayer local d'abord
    final localMeds = await LocalStorageService.getMedications();
    if (localMeds.isNotEmpty) {
      // Sync en arrière-plan
      _syncFromCloud(userId);
    
      return localMeds.where((m) => m.userId == userId).toList();
    }

    // 2. Si vide localement → chercher dans Firestore
    return await _syncFromCloud(userId);
  }

  Future<List<Medication>> _syncFromCloud(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .get();
      final meds = snapshot.docs
          .map((doc) => Medication.fromMap(doc.data()))
          .toList();
      // Mettre à jour le cache local
      await LocalStorageService.saveMedications(meds);
      return meds;
    } catch (e) {
      return [];
    }
  }

  // Supprimer un médicament
  Future<void> deleteMedication(String medicationId, String userId) async {
    // 1. Supprimer localement
    final localMeds = await LocalStorageService.getMedications();
    localMeds.removeWhere((m) => m.id == medicationId);
    await LocalStorageService.saveMedications(localMeds);

    // 2. Supprimer du cloud
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('medications')
        .doc(medicationId)
        .delete();
  }
}