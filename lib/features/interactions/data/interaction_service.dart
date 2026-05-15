import 'package:dio/dio.dart';

class InteractionService {
  final Dio _dio = Dio();
  static const String _geminiApiKey = 'AIzaSyDT0L1vASz9UuYfFHACSOfqKGlBYoc87ts';

  // Base locale des interactions connues
  static const Map<String, Map<String, Map<String, String>>> _knownInteractions = {
    'warfarin': {
      'ibuprofen': {'severity': 'high', 'description': 'Risque hémorragique élevé'},
      'aspirin': {'severity': 'high', 'description': 'Augmentation du risque de saignement'},
      'aspirine': {'severity': 'high', 'description': 'Augmentation du risque de saignement'},
      'naproxen': {'severity': 'high', 'description': 'Risque hémorragique élevé'},
      'metronidazole': {'severity': 'high', 'description': 'Augmente l\'effet anticoagulant'},
      'fluconazole': {'severity': 'high', 'description': 'Augmente les niveaux de warfarine'},
      'amiodarone': {'severity': 'high', 'description': 'Potentialise l\'effet anticoagulant'},
      'paracetamol': {'severity': 'moderate', 'description': 'Peut augmenter l\'effet anticoagulant à forte dose'},
      'doliprane': {'severity': 'moderate', 'description': 'Peut augmenter l\'effet anticoagulant à forte dose'},
      'panadol': {'severity': 'moderate', 'description': 'Peut augmenter l\'effet anticoagulant à forte dose'},
      'panadole': {'severity': 'moderate', 'description': 'Peut augmenter l\'effet anticoagulant à forte dose'},
    },
    'ibuprofen': {
      'warfarin': {'severity': 'high', 'description': 'Risque hémorragique élevé'},
      'aspirin': {'severity': 'moderate', 'description': 'Augmentation des effets gastro-intestinaux'},
      'aspirine': {'severity': 'moderate', 'description': 'Augmentation des effets gastro-intestinaux'},
      'lithium': {'severity': 'high', 'description': 'Augmente la toxicité du lithium'},
      'methotrexate': {'severity': 'high', 'description': 'Augmente la toxicité du méthotrexate'},
    },
    'metformin': {
      'alcohol': {'severity': 'high', 'description': 'Risque d\'acidose lactique'},
      'iodine': {'severity': 'moderate', 'description': 'Risque d\'insuffisance rénale'},
    },
    'metformine': {
      'alcool': {'severity': 'high', 'description': 'Risque d\'acidose lactique'},
    },
    'aspirine': {
      'warfarin': {'severity': 'high', 'description': 'Augmentation du risque de saignement'},
      'ibuprofen': {'severity': 'moderate', 'description': 'Effets gastro-intestinaux augmentés'},
      'heparin': {'severity': 'high', 'description': 'Risque hémorragique majeur'},
    },
    'aspirin': {
      'warfarin': {'severity': 'high', 'description': 'Augmentation du risque de saignement'},
      'ibuprofen': {'severity': 'moderate', 'description': 'Effets gastro-intestinaux augmentés'},
    },
    'simvastatin': {
      'amiodarone': {'severity': 'high', 'description': 'Risque de myopathie'},
      'clarithromycin': {'severity': 'high', 'description': 'Augmente le risque de rhabdomyolyse'},
    },
    'ciprofloxacin': {
      'antacids': {'severity': 'moderate', 'description': 'Réduit l\'absorption de la ciprofloxacine'},
      'warfarin': {'severity': 'high', 'description': 'Potentialise l\'effet anticoagulant'},
    },
  };

  Map<String, String>? _checkLocalInteraction(String drug1, String drug2) {
    final d1 = drug1.toLowerCase().trim();
    final d2 = drug2.toLowerCase().trim();

    if (_knownInteractions.containsKey(d1) &&
        _knownInteractions[d1]!.containsKey(d2)) {
      return _knownInteractions[d1]![d2];
    }
    if (_knownInteractions.containsKey(d2) &&
        _knownInteractions[d2]!.containsKey(d1)) {
      return _knownInteractions[d2]![d1];
    }
    return null;
  }

  Future<String> explainInteraction(
      String drug1, String drug2, String severity, String description) async {
    try {
      final response = await _dio.post(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_geminiApiKey',
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text': 'Un patient prend $drug1 et $drug2 ensemble. '
                      'Sévérité de l\'interaction: $severity. '
                      'Description: $description. '
                      'Explique en 2-3 phrases simples en français pourquoi '
                      'c\'est dangereux et ce que le patient doit faire.',
                }
              ]
            }
          ]
        },
      );
      return response.data['candidates'][0]['content']['parts'][0]['text'];
    } catch (e) {
      return 'Interaction détectée entre $drug1 et $drug2. '
          'Sévérité: $severity. $description. '
          'Consultez votre médecin immédiatement.';
    }
  }

  Future<List<Map<String, dynamic>>> checkAllInteractions(
      List<String> drugNames) async {
    final List<Map<String, dynamic>> results = [];

    for (int i = 0; i < drugNames.length; i++) {
      for (int j = i + 1; j < drugNames.length; j++) {
        final drug1 = drugNames[i];
        final drug2 = drugNames[j];

        final interaction = _checkLocalInteraction(drug1, drug2);

        if (interaction != null) {
          final explanation = await explainInteraction(
            drug1,
            drug2,
            interaction['severity']!,
            interaction['description']!,
          );
          results.add({
            'drug1': drug1,
            'drug2': drug2,
            'severity': interaction['severity'],
            'description': interaction['description'],
            'explanation': explanation,
          });
        }
      }
    }
    return results;
  }
}