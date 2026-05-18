// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'MedReminder';

  @override
  String get medications => 'Mes Médicaments';

  @override
  String get addMedication => 'Ajouter';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get interactions => 'Interactions';

  @override
  String get logout => 'Déconnexion';

  @override
  String get noMedications => 'Aucun médicament ajouté';

  @override
  String get medicationAdded => 'Médicament ajouté avec succès !';

  @override
  String get medicationDeleted => 'Médicament supprimé';

  @override
  String get checkInteractions => 'Vérifier interactions';

  @override
  String get profile => 'Mon Profil';
}
