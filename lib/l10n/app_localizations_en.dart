// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MedReminder';

  @override
  String get medications => 'My Medications';

  @override
  String get addMedication => 'Add';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get interactions => 'Interactions';

  @override
  String get logout => 'Logout';

  @override
  String get noMedications => 'No medications added';

  @override
  String get medicationAdded => 'Medication added successfully!';

  @override
  String get medicationDeleted => 'Medication deleted';

  @override
  String get checkInteractions => 'Check interactions';

  @override
  String get profile => 'My Profile';
}
