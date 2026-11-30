import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

class AIService {
  AIService({http.Client? client}) : _client = client ?? http.Client();

  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY');

  final http.Client _client;
  final Random _random = Random();

  static const Map<String, String> languageNames = {
    'English': 'English',
    'Français': 'French',
    'Español': 'Spanish',
    'العربية': 'Arabic',
  };

  Future<String> getFortune(String language) async {
    if (apiKey.isNotEmpty) {
      try {
        final languageName = languageNames[language] ?? 'English';
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent',
        );
        final response = await _client.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'text':
                        'Act as a funny fortune teller. Generate exactly one short, absurd, funny prediction in $languageName. Keep it to one sentence.',
                  },
                ],
              },
            ],
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>;
          final content =
              candidates.first['content']['parts'].first['text'] as String;
          return content.trim();
        }
      } catch (_) {
        // Fall back to the local fortune pool when the API is unavailable.
      }
    }

    return _demoFortunes[language]![_random.nextInt(
      _demoFortunes[language]!.length,
    )];
  }

  static const Map<String, List<String>> _demoFortunes = {
    'English': [
      'Tomorrow, a pigeon will judge your fashion choices.',
      'Your coffee will reveal an opportunity that is mostly caffeinated.',
      'A mysterious sock will become the key to your success.',
    ],
    'Français': [
      'Demain, ton téléphone te trahira devant ton chat.',
      'Une étoile te donnera un conseil, mais elle aura mauvaise connexion.',
      'Ton parapluie deviendra célèbre sans jamais quitter la maison.',
    ],
    'Español': [
      'Un plátano sabio te dará un consejo importante.',
      'Mañana encontrarás la respuesta dentro de una caja de cereal.',
      'Una nube será tu asesor personal durante exactamente siete minutos.',
    ],
    'العربية': [
      'غداً، ستقابل سلحفاة تعرف رقم الحظ الخاص بك.',
      'ستخبرك فنجانك أن غداً موعدك مع مغامرة صغيرة.',
      'ستجد نجماً ضائعاً، وسيطلب منك إبقاء الأمر سراً.',
    ],
  };
}
