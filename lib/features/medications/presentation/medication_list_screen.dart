import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/presentation/auth_provider.dart';
import '../../../features/reminders/data/reminder_service.dart';
import '../../interactions/presentation/interaction_screen.dart';
import 'medication_provider.dart';
import 'add_medication_screen.dart';
import 'package:med_reminder/main.dart';

class MedicationListScreen extends ConsumerStatefulWidget {
  const MedicationListScreen({super.key});

  @override
  ConsumerState<MedicationListScreen> createState() =>
      _MedicationListScreenState();
}

class _MedicationListScreenState extends ConsumerState<MedicationListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ReminderService.start(context);
    });
  }

  @override
  void dispose() {
    ReminderService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final medicationsAsync = ref.watch(medicationNotifierProvider);
    final locale = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Médicaments'),
        actions: [
          // Bouton langue FR/EN
          IconButton(
            icon: Text(
              locale.languageCode == 'fr' ? '🇫🇷' : '🇬🇧',
              style: const TextStyle(fontSize: 20),
            ),
            tooltip: 'Changer la langue',
            onPressed: () {
              ref.read(languageProvider.notifier).state =
                  locale.languageCode == 'fr'
                      ? const Locale('en')
                      : const Locale('fr');
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outlined),
            tooltip: 'Profil & JWT',
            onPressed: () => context.go('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.dashboard_outlined),
            tooltip: 'Dashboard',
            onPressed: () => context.go('/dashboard'),
          ),
          IconButton(
            icon: const Icon(Icons.biotech_outlined),
            tooltip: 'Vérifier interactions',
            onPressed: () {
              final meds =
                  ref.read(medicationNotifierProvider).valueOrNull ?? [];
              if (meds.length < 2) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Ajoutez au moins 2 médicaments pour vérifier les interactions'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InteractionScreen(
                    medicationNames: meds.map((m) => m.name).toList(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              ReminderService.stop();
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
        ),
        backgroundColor: const Color(0xFF4CAF82),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          locale.languageCode == 'fr' ? 'Ajouter' : 'Add',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: medicationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erreur: $err')),
        data: (medications) {
          if (medications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication_outlined,
                      size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    locale.languageCode == 'fr'
                        ? 'Aucun médicament ajouté'
                        : 'No medications added',
                    style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    locale.languageCode == 'fr'
                        ? 'Appuyez sur + pour commencer'
                        : 'Press + to get started',
                    style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(medicationNotifierProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: medications.length,
              itemBuilder: (context, index) {
                final med = medications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF82).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.medication_rounded,
                        color: Color(0xFF4CAF82),
                      ),
                    ),
                    title: Text(
                      med.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('${med.dosage} — ${med.frequency}'),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          children: med.times
                              .map((t) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4CAF82)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      t,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4CAF82),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        await ref
                            .read(medicationNotifierProvider.notifier)
                            .deleteMedication(med.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                locale.languageCode == 'fr'
                                    ? 'Médicament supprimé'
                                    : 'Medication deleted',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}