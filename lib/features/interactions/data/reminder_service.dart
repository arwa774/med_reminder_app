import 'dart:async';
import 'package:flutter/material.dart';
import '../../medications/data/medication_repository.dart';
import '../../../models/medication.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReminderService {
  static Timer? _timer;
  static BuildContext? _context;
  static final MedicationRepository _repository = MedicationRepository();

  static void start(BuildContext context) {
    _context = context;
    _timer?.cancel();
    // Vérifie toutes les minutes
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _check());
    _check(); // Vérifie immédiatement au démarrage
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> _check() async {
    if (_context == null) return;
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final now = TimeOfDay.now();
    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final medications = await _repository.getMedications(userId);

    for (final med in medications) {
      if (med.times.contains(currentTime)) {
        _showReminder(med);
      }
    }
  }

  static void _showReminder(Medication med) {
    if (_context == null) return;
    ScaffoldMessenger.of(_context!).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        backgroundColor: const Color(0xFF4CAF82),
        content: Row(
          children: [
            const Icon(Icons.medication_rounded,
                color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '⏰ Rappel médicament !',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Il est l\'heure de prendre : ${med.name} (${med.dosage})',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Pris ✓',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }
}